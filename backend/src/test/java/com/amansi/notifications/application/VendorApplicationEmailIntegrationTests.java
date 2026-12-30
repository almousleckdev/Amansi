package com.amansi.notifications.application;

import com.amansi.identityinfrastructure.domain.SessionSlot;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.CategoryQueryService;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.InMemoryDocumentStorageConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.RecordingEmailSender;
import com.amansi.testsupport.RecordingEmailSenderConfiguration;
import com.amansi.vendormanagement.application.VendorApplicationReviewService;
import com.amansi.vendormanagement.application.VendorRegistrationService;
import com.amansi.vendormanagement.domain.IdDocumentType;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.mock.web.MockMultipartFile;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

import static org.assertj.core.api.Assertions.assertThat;
import static org.awaitility.Awaitility.await;

@SpringBootTest
@Import({InMemoryDocumentStorageConfiguration.class, RecordingEmailSenderConfiguration.class})
class VendorApplicationEmailIntegrationTests extends PostgresRedisIntegrationTest {

    private static final AtomicInteger COUNTER = new AtomicInteger(5000);

    @Autowired
    VendorRegistrationService registrationService;

    @Autowired
    VendorApplicationReviewService reviewService;

    @Autowired
    VendorStaffAccountAuthRepository staffAccounts;

    @Autowired
    CategoryQueryService categories;

    @Autowired
    RecordingEmailSender emails;

    @AfterEach
    void cleanUp() {
        AdminActorContext.clear();
    }

    private void actAsAdmin(Permission... permissions) {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(permissions)));
    }

    private MockMultipartFile file(String name) {
        return new MockMultipartFile(name, name + ".jpg", "image/jpeg", name.getBytes());
    }

    private record Applicant(UUID businessId, String email) {
    }

    private Applicant apply() {
        var number = COUNTER.incrementAndGet();
        var email = "owner%d@amansigrill.ml".formatted(number);
        var account = VendorStaffAccount.registerViaPhone(PhoneNumber.of("+2237091%04d".formatted(number)), Instant.now());
        staffAccounts.save(account);
        var result = registrationService.submitRegistration(
            account.id(), "Secret-Pass-1", "Naddina SARL", "Naddina Grill", PhoneNumber.of("+2237093%04d".formatted(number)),
            Email.of(email), BusinessType.RESTAURANT, file("certificate"), "Ibrahim Traore",
            IdDocumentType.PASSPORT, file("idFront"), file("idBack"), null,
            categories.activeTopLevel().get(0).id(), List.of(), List.of(), SessionSlot.MAIN);
        return new Applicant(result.business().id().value(), email);
    }

    @Test
    void theOwnerGetsAnEmailWhenTheApplicationIsSubmitted() {
        var applicant = apply();

        await().atMost(Duration.ofSeconds(15)).untilAsserted(() ->
            assertThat(emails.sentTo(applicant.email())).hasSize(1));
        var message = emails.sentTo(applicant.email()).get(0);
        assertThat(message.subject()).contains("candidature reçue").contains("application received");
        assertThat(message.textBody()).contains("Naddina Grill");
        assertThat(message.htmlBody()).contains("Naddina Grill");
    }

    @Test
    void theOwnerGetsAnEmailWhenTheApplicationIsApproved() {
        var applicant = apply();
        actAsAdmin(Permission.BUSINESS_APPROVE);

        reviewService.approve(applicant.businessId());

        await().atMost(Duration.ofSeconds(15)).untilAsserted(() ->
            assertThat(emails.sentTo(applicant.email())).anyMatch(message -> message.subject().contains("approuvé")));
    }

    @Test
    void theOwnerGetsTheReasonByEmailWhenTheApplicationIsRejected() {
        var applicant = apply();
        actAsAdmin(Permission.BUSINESS_REJECT);

        reviewService.reject(applicant.businessId(), "The business certificate is not readable");

        await().atMost(Duration.ofSeconds(15)).untilAsserted(() ->
            assertThat(emails.sentTo(applicant.email()))
                .anyMatch(message -> message.textBody().contains("The business certificate is not readable")));
    }

    @Test
    void aFinalRejectionSaysSoAndOffersNoWayToResubmit() {
        var applicant = apply();
        actAsAdmin(Permission.BUSINESS_REJECT);

        reviewService.reject(applicant.businessId(), "Fraudulent documents", false);

        await().atMost(Duration.ofSeconds(15)).untilAsserted(() ->
            assertThat(emails.sentTo(applicant.email()))
                .anyMatch(message -> message.textBody().contains("This decision is final")));
    }

    @Test
    void theOwnerIsToldBySuspensionAndReactivation() {
        var applicant = apply();
        actAsAdmin(Permission.BUSINESS_APPROVE, Permission.BUSINESS_SUSPEND, Permission.BUSINESS_REACTIVATE);
        reviewService.approve(applicant.businessId());

        reviewService.suspend(applicant.businessId(), "Hygiene complaints");
        reviewService.reactivate(applicant.businessId());

        await().atMost(Duration.ofSeconds(15)).untilAsserted(() -> {
            assertThat(emails.sentTo(applicant.email())).anyMatch(message -> message.textBody().contains("Hygiene complaints"));
            assertThat(emails.sentTo(applicant.email())).anyMatch(message -> message.subject().contains("réactivé"));
        });
    }
}
