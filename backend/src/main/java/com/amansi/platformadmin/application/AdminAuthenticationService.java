package com.amansi.platformadmin.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPair;
import com.amansi.platform.api.AccountLockedException;
import com.amansi.platform.api.AccountNotApprovedException;
import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platformadmin.domain.AdminAuthenticationResult;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.AuditResult;
import com.amansi.sharedkernel.RawPassword;
import org.jspecify.annotations.Nullable;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class AdminAuthenticationService {

    private final AdminUserRepository accountRepository;
    private final TokenService tokenService;
    private final PasswordEncoder passwordEncoder;
    private final AuditLogService auditLogService;
    private final Clock clock;

    public AdminAuthenticationService(AdminUserRepository accountRepository, TokenService tokenService, PasswordEncoder passwordEncoder,
            AuditLogService auditLogService, Clock clock) {
        this.accountRepository = accountRepository;
        this.tokenService = tokenService;
        this.passwordEncoder = passwordEncoder;
        this.auditLogService = auditLogService;
        this.clock = clock;
    }

    @Transactional
    public AdminAuthenticationResult login(String username, String rawPassword, @Nullable String ipAddress, @Nullable String userAgent) {
        var account = accountRepository.findByUsername(username)
            .orElseThrow(() -> new InvalidCredentialsException("incorrect username or password"));
        var now = clock.instant();

        if (account.isLocked(now)) {
            auditLogService.record(account.id(), "ADMIN_LOGIN_FAILED", "AdminUser", account.id().toString(),
                AuditResult.FAILURE, ipAddress, userAgent, "account locked");
            throw new AccountLockedException("account is locked, try again later");
        }

        if (!account.isActive()) {
            auditLogService.record(account.id(), "ADMIN_LOGIN_FAILED", "AdminUser", account.id().toString(),
                AuditResult.FAILURE, ipAddress, userAgent, "account suspended");
            throw new AccountNotApprovedException("account is suspended");
        }

        if (!passwordEncoder.matches(rawPassword, account.passwordHash())) {
            account.recordFailedLogin(now);
            accountRepository.save(account);
            auditLogService.record(account.id(), "ADMIN_LOGIN_FAILED", "AdminUser", account.id().toString(),
                AuditResult.FAILURE, ipAddress, userAgent, null);
            throw new InvalidCredentialsException("incorrect username or password");
        }

        account.recordSuccessfulLogin();
        accountRepository.save(account);
        auditLogService.record(account.id(), "ADMIN_LOGIN_SUCCESS", "AdminUser", account.id().toString(),
            AuditResult.SUCCESS, ipAddress, userAgent, null);

        var tokenPair = tokenService.issueTokenPair(account.id(), ActorType.PLATFORM_ADMIN);
        return new AdminAuthenticationResult(tokenPair, account.mustChangePassword());
    }

    public TokenPair refresh(String refreshToken) {
        return tokenService.rotateRefreshToken(refreshToken, ActorType.PLATFORM_ADMIN);
    }

    @Transactional
    public void changePassword(UUID adminId, String rawPassword) {
        var password = RawPassword.of(rawPassword);

        var account = accountRepository.findById(adminId)
            .orElseThrow(() -> new AccountNotFoundException(adminId.toString()));
        account.changePassword(passwordEncoder.encode(password.value()));
        accountRepository.save(account);

        auditLogService.record(account.id(), "ADMIN_PASSWORD_CHANGED", "AdminUser", account.id().toString(),
            AuditResult.SUCCESS, null, null, null);
    }
}
