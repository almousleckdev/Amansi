package com.amansi.customeridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;

import org.jspecify.annotations.Nullable;

import java.util.Optional;
import java.util.UUID;

public interface CustomerAccountRepository {

    Optional<CustomerAccount> findById(UUID id);

    Optional<CustomerAccount> findByPhoneNumber(PhoneNumber phoneNumber);

    Optional<CustomerAccount> findByGoogleSubject(String googleSubject);

    Optional<CustomerAccount> findByAppleSubject(String appleSubject);

    CustomerPage search(
        String phoneFragment, @Nullable CustomerSignInMethod signInMethod, @Nullable CustomerAccountStatus status,
        int page, int size);

    CustomerAccount save(CustomerAccount account);
}
