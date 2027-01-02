package com.amansi.customeridentity.application;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.CustomerAccountStatus;
import com.amansi.identityinfrastructure.application.PasswordReconfirmation;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.sharedkernel.Email;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@NamedInterface
@Service
public class CustomerProfileService {

    private static final Set<String> ACCEPTED_AVATAR_TYPES = Set.of("image/jpeg", "image/png", "image/webp");
    private static final String SELF_SERVICE_DELETE_REASON = "Deleted by customer";
    private static final String AVATAR_DOCUMENT_TYPE = "CUSTOMER_AVATAR";

    private final CustomerAccountRepository accountRepository;
    private final DocumentStorageService storageService;
    private final TokenService tokenService;
    private final PasswordReconfirmation passwordReconfirmation;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public CustomerProfileService(
            CustomerAccountRepository accountRepository, DocumentStorageService storageService,
            TokenService tokenService, PasswordReconfirmation passwordReconfirmation, ApplicationEventPublisher events,
            Clock clock) {
        this.accountRepository = accountRepository;
        this.storageService = storageService;
        this.tokenService = tokenService;
        this.passwordReconfirmation = passwordReconfirmation;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public CustomerAccount getProfile(UUID accountId) {
        return findAccount(accountId);
    }

    @Transactional(readOnly = true)
    public Map<UUID, CustomerSummary> summariesOf(Collection<UUID> accountIds) {
        var summaries = new HashMap<UUID, CustomerSummary>();
        accountRepository.findAllById(accountIds).forEach(account ->
            summaries.put(account.id(), new CustomerSummary(account.id(), account.name(), account.avatarUrl())));
        return summaries;
    }

    @Transactional(readOnly = true)
    public Map<UUID, CustomerFace> facesOf(Collection<UUID> accountIds) {
        return accountRepository.findAllById(accountIds).stream()
            .filter(account -> account.status() != CustomerAccountStatus.DELETED)
            .collect(Collectors.toMap(
                CustomerAccount::id, account -> new CustomerFace(firstNameOf(account.name()), account.avatarUrl())));
    }

    @Transactional(readOnly = true)
    public Optional<CustomerStanding> standingOf(UUID accountId) {
        return accountRepository.findById(accountId).map(account -> new CustomerStanding(
            account.id(), account.phoneNumber() == null ? null : account.phoneNumber().value(), firstNameOf(account.name()),
            account.status() == CustomerAccountStatus.ACTIVE));
    }

    private static @Nullable String firstNameOf(@Nullable String name) {
        return name == null || name.isBlank() ? null : name.strip().split("\\s+")[0];
    }

    @Transactional(readOnly = true)
    public Map<UUID, String> avatarUrlsOf(Collection<UUID> accountIds) {
        var avatars = new HashMap<UUID, String>();
        summariesOf(accountIds).forEach((id, summary) -> {
            var avatarUrl = summary.avatarUrl();
            if (avatarUrl != null) {
                avatars.put(id, avatarUrl);
            }
        });
        return avatars;
    }

    @Transactional
    public CustomerAccount updateProfile(UUID accountId, @Nullable String name, @Nullable String email) {
        var account = findAccount(accountId);
        account.updateProfile(name, email == null || email.isBlank() ? null : Email.of(email));
        return accountRepository.save(account);
    }

    @Transactional
    public CustomerAccount replaceAvatar(UUID accountId, MultipartFile file) {
        if (file.isEmpty() || file.getContentType() == null || !ACCEPTED_AVATAR_TYPES.contains(file.getContentType())) {
            throw new DomainException("the avatar must be a JPG, PNG or WebP image");
        }
        var account = findAccount(accountId);
        account.attachAvatar(storageService.upload(accountId, AVATAR_DOCUMENT_TYPE, file));
        return accountRepository.save(account);
    }

    @Transactional
    public void deleteAccount(UUID accountId, @Nullable String password) {
        var account = findAccount(accountId);
        passwordReconfirmation.require(accountId, account.passwordHash(), password);
        events.publishEvent(new CustomerAccountDeletionRequested(accountId));
        var avatarUrl = account.avatarUrl();
        account.erase(SELF_SERVICE_DELETE_REASON, clock.instant());
        accountRepository.save(account);
        tokenService.revokeSessions(accountId, ActorType.CUSTOMER);
        events.publishEvent(new CustomerAccountDeleted(accountId, avatarUrl));
    }

    private CustomerAccount findAccount(UUID accountId) {
        return accountRepository.findById(accountId)
            .orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
    }
}
