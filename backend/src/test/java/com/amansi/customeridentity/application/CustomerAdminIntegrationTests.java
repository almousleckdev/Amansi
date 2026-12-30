package com.amansi.customeridentity.application;

import com.amansi.testsupport.AccountInbox;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.CustomerSignInMethod;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class CustomerAdminIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired
    CustomerAdminService service;

    @Autowired
    CustomerAccountRepository repository;

    @Autowired
    AccountNotificationService notifications;

    @AfterEach
    void cleanUp() {
        AdminActorContext.clear();
    }

    private void actAsReader() {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.CUSTOMER_READ)));
    }

    @Test
    void anAdminSearchesCustomersByPhoneAndFiltersBySignInMethod() {
        repository.save(CustomerAccount.registerViaPhone(PhoneNumber.of("+22376001001"), Instant.now()));
        repository.save(CustomerAccount.registerViaGoogle("google-subject-search", Instant.now()));
        actAsReader();

        var byPhone = service.list("7600100", null, null, 0, 20);
        var google = service.list(null, CustomerSignInMethod.GOOGLE, null, 0, 100);

        assertThat(byPhone.items()).extracting(item -> item.phoneNumber()).containsExactly("+22376001001");
        assertThat(byPhone.items().get(0).signInMethods()).containsExactly(CustomerSignInMethod.PHONE);
        assertThat(google.items()).isNotEmpty().allMatch(item -> item.signInMethods().contains(CustomerSignInMethod.GOOGLE));
    }

    @Test
    void aCustomerIsToldWhenTheirAccountIsBlockedAndUnblocked() {
        var customer = repository.save(CustomerAccount.registerViaPhone(PhoneNumber.of("+22376009001"), Instant.now())).id();
        AdminActorContext.set(new ResolvedAdminActor(
            UUID.randomUUID(), Set.of(Permission.CUSTOMER_BLOCK, Permission.CUSTOMER_UNBLOCK)));

        service.block(customer, "Fraude");
        service.unblock(customer);

        var inbox = new AccountInbox(notifications, customer);
        inbox.whenAtLeast(2);
        assertThat(inbox.types()).containsExactlyInAnyOrder(
            NotificationType.CUSTOMER_BLOCKED, NotificationType.CUSTOMER_UNBLOCKED);
    }

    @Test
    void listingIsPaginatedAndNewestFirst() {
        for (int index = 0; index < 3; index++) {
            repository.save(CustomerAccount.registerViaPhone(PhoneNumber.of("+2237602000" + index), Instant.now().plusSeconds(index)));
        }
        actAsReader();

        var firstPage = service.list("7602000", null, null, 0, 2);
        var secondPage = service.list("7602000", null, null, 1, 2);

        assertThat(firstPage.total()).isEqualTo(3);
        assertThat(firstPage.items()).extracting(item -> item.phoneNumber()).containsExactly("+22376020002", "+22376020001");
        assertThat(secondPage.items()).extracting(item -> item.phoneNumber()).containsExactly("+22376020000");
    }

    @Test
    void detailReportsPasswordPresenceWithoutExposingCredentials() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22376003001"), Instant.now());
        account.setPasswordHash("hash");
        repository.save(account);
        actAsReader();

        var detail = service.detail(account.id());

        assertThat(detail.hasPassword()).isTrue();
        assertThat(detail.phoneVerified()).isTrue();
        assertThat(detail.registeredAt()).isNotNull();
    }

    @Test
    void anUnknownCustomerIsNotFoundAndInvalidPagingIsAClientError() {
        actAsReader();

        assertThatThrownBy(() -> service.detail(UUID.randomUUID())).isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> service.list(null, null, null, -1, 20)).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> service.list(null, null, null, 0, 1000)).isInstanceOf(DomainException.class);
    }

    @Test
    void readingCustomersRequiresThePermission() {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.DRIVER_READ)));

        assertThatThrownBy(() -> service.list(null, null, null, 0, 20)).isInstanceOf(AuthorizationDeniedException.class);
    }
}
