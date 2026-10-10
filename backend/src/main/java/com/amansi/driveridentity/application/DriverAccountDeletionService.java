package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.identityinfrastructure.application.PasswordReconfirmation;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.StateTransitions;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
public class DriverAccountDeletionService {

    private static final String SELF_SERVICE_DELETE_REASON = "Deleted by the rider";

    private final DriverAccountRepository accounts;
    private final TokenService tokenService;
    private final PasswordReconfirmation passwordReconfirmation;
    private final ApplicationEventPublisher events;

    public DriverAccountDeletionService(
            DriverAccountRepository accounts, TokenService tokenService, PasswordReconfirmation passwordReconfirmation,
            ApplicationEventPublisher events) {
        this.accounts = accounts;
        this.tokenService = tokenService;
        this.passwordReconfirmation = passwordReconfirmation;
        this.events = events;
    }

    @Transactional
    public void deleteOwnAccount(UUID driverId, @Nullable String password) {
        var account = accounts.findByIdForUpdate(driverId)
            .orElseThrow(() -> new AccountNotFoundException(driverId.toString()));
        passwordReconfirmation.require(driverId, account.passwordHash(), password);
        events.publishEvent(new DriverAccountDeletionRequested(driverId));
        StateTransitions.run(() -> account.eraseOnRequest(SELF_SERVICE_DELETE_REASON));
        accounts.save(account);
        tokenService.revokeSessions(driverId, ActorType.DRIVER);
        events.publishEvent(new DriverAccountDeleted(driverId));
    }
}
