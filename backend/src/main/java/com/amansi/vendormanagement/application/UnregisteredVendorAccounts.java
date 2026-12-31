package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionTemplate;

import java.util.Map;
import java.util.UUID;
import java.util.function.Function;

@Component
class UnregisteredVendorAccounts {

    static final String ALREADY_REGISTERED_CODE = "ACCOUNT_ALREADY_REGISTERED";

    private final VendorStaffAccountAuthRepository accounts;
    private final TransactionTemplate transaction;

    UnregisteredVendorAccounts(
            VendorStaffAccountAuthRepository accounts,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction) {
        this.accounts = accounts;
        this.transaction = transaction;
    }

    <T> T whileLocked(UUID accountId, Function<VendorStaffAccount, T> change) {
        return transaction.execute(status -> {
            var account = accounts.findByIdForUpdate(accountId)
                .filter(found -> !found.isRemoved())
                .orElseThrow(() -> new InvalidCredentialsException("this account no longer exists"));
            if (account.isLinkedToBusiness()) {
                throw new ConflictException(
                    "this account already has a business", ALREADY_REGISTERED_CODE, Map.of());
            }
            return change.apply(account);
        });
    }
}
