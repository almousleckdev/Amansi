package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.DriverPayoutAccount;
import com.amansi.paymentscommission.domain.DriverPayoutAccountRepository;
import com.amansi.paymentscommission.domain.PayoutProvider;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Optional;
import java.util.UUID;

@Service
public class DriverPayoutAccountService {

    private final DriverPayoutAccountRepository accounts;
    private final Clock clock;

    public DriverPayoutAccountService(DriverPayoutAccountRepository accounts, Clock clock) {
        this.accounts = accounts;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public Optional<DriverPayoutAccount> of(UUID driverId) {
        return accounts.find(driverId);
    }

    @Transactional
    public DriverPayoutAccount save(UUID driverId, String accountReference) {
        var account = new DriverPayoutAccount(driverId, PayoutProvider.STRIPE_TEST, accountReference, clock.instant());
        accounts.save(account);
        return account;
    }
}
