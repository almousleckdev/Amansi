package com.amansi.notifications.application;

import com.amansi.notifications.domain.NotificationType;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.AccountInbox;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.vendormanagement.application.VendorApplicationApproved;
import com.amansi.vendormanagement.application.VendorApplicationRejected;
import com.amansi.vendormanagement.application.VendorBusinessDeactivated;
import com.amansi.vendormanagement.application.VendorBusinessReactivated;
import com.amansi.vendormanagement.application.VendorBusinessSuspended;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.transaction.support.TransactionTemplate;

import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class RestaurantAccountNotificationIntegrationTests extends PostgresIntegrationTest {

    @Autowired AccountNotificationService notifications;
    @Autowired ApplicationEventPublisher events;
    @Autowired TransactionTemplate transaction;

    @Test
    void everyDecisionOnARestaurantReachesItsInboxWithTheReason() {
        new StorefrontSeed(postgres.getJdbcUrl()).reset();
        var business = UUID.randomUUID();
        var name = "Chez Awa";
        var email = "awa@example.com";

        for (var event : List.of(
                new VendorApplicationRejected(business, name, email, "Photo illisible", true),
                new VendorApplicationApproved(business, name, email),
                new VendorBusinessSuspended(business, name, email, "Plaintes"),
                new VendorBusinessReactivated(business, name, email),
                new VendorBusinessDeactivated(business, name, email, "Fermeture"))) {
            transaction.executeWithoutResult(status -> events.publishEvent(event));
        }

        var inbox = new AccountInbox(notifications, business);
        inbox.whenAtLeast(5);
        assertThat(inbox.types()).containsExactlyInAnyOrder(
            NotificationType.BUSINESS_REJECTED, NotificationType.BUSINESS_APPROVED, NotificationType.BUSINESS_SUSPENDED,
            NotificationType.BUSINESS_REACTIVATED, NotificationType.BUSINESS_DEACTIVATED);
        assertThat(inbox.all()).anySatisfy(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.BUSINESS_SUSPENDED);
            assertThat(notification.params()).containsEntry("reason", "Plaintes").doesNotContainValue(email);
        });
    }
}
