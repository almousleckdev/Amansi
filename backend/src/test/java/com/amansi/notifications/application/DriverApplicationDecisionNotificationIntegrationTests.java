package com.amansi.notifications.application;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.driveridentity.domain.DriverSubmissionState;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.AdminTokens;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.RecordingPushSender;
import com.amansi.testsupport.RecordingPushSenderConfiguration;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.function.BooleanSupplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(RecordingPushSenderConfiguration.class)
class DriverApplicationDecisionNotificationIntegrationTests extends PostgresRedisIntegrationTest {

    private static final AtomicInteger COUNTER = new AtomicInteger(3000);
    private static final String APPLICANT_DEVICE = "/api/v1/driver/profile/push-token";

    @Autowired MockMvc mockMvc;
    @Autowired DriverAccountRepository accounts;
    @Autowired DriverProfileRepository profiles;
    @Autowired AccountNotificationService notifications;
    @Autowired TokenService tokenService;
    @Autowired RecordingPushSender sender;
    @Autowired RoleRepository roleRepository;
    @Autowired AdminUserRepository adminUserRepository;
    @Autowired PasswordEncoder passwordEncoder;
    @Autowired Clock clock;

    String reviewer;
    UUID applicantId;

    @BeforeEach
    void setUp() {
        sender.reset();
        reviewer = new AdminTokens(roleRepository, adminUserRepository, passwordEncoder, tokenService, clock)
            .bearerWith(Set.of(Permission.DRIVER_READ, Permission.DRIVER_APPROVE, Permission.DRIVER_REJECT,
                Permission.DRIVER_SUSPEND, Permission.DRIVER_REACTIVATE, Permission.DRIVER_DEACTIVATE));
        applicantId = submittedApplicant();
    }

    private UUID submittedApplicant() {
        var account = accounts.save(
            DriverAccount.registerViaPhone(PhoneNumber.of("+2237519" + COUNTER.incrementAndGet()), Instant.now()));
        var draft = DriverProfile.startFor(account.id(), Instant.now());
        profiles.save(DriverProfile.reconstitute(
            draft.id(), draft.driverAccountId(), draft.createdAt(), draft.personalInfo(), draft.applicantDetails(),
            draft.vehicleDetails(), draft.documents(), draft.emergencyContact(), draft.marketingPreferences(),
            draft.legalConsents(), new DriverSubmissionState(true, Instant.now())));
        return account.id();
    }

    private String token(TokenPurpose purpose) {
        return "Bearer " + tokenService.issueAccessToken(applicantId, ActorType.DRIVER, purpose, Duration.ofMinutes(15));
    }

    private void registerApplicantPhone() throws Exception {
        mockMvc.perform(put(APPLICANT_DEVICE).header("Authorization", token(TokenPurpose.ONBOARDING))
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"token\":\"applicant-phone\",\"platform\":\"ANDROID\",\"locale\":\"fr\"}"))
            .andExpect(status().isNoContent());
    }

    private void decide(String decision, String body) throws Exception {
        mockMvc.perform(post("/api/v1/admin/drivers/" + applicantId + "/" + decision)
                .header("Authorization", reviewer).contentType(MediaType.APPLICATION_JSON).content(body))
            .andExpect(status().is2xxSuccessful());
    }

    private List<Notification> inbox() {
        return notifications.pageOf(applicantId, new PageRequest(0, 50)).items();
    }

    private static void await(BooleanSupplier condition) throws InterruptedException {
        for (var attempt = 0; attempt < 100 && !condition.getAsBoolean(); attempt++) {
            Thread.sleep(100);
        }
        assertThat(condition.getAsBoolean()).isTrue();
    }

    @Test
    void anApprovedApplicantIsToldOnTheirPhoneBeforeTheyEverSignIn() throws Exception {
        registerApplicantPhone();

        decide("approve", "{}");

        await(() -> !sender.sent().isEmpty());
        assertThat(inbox()).singleElement()
            .satisfies(item -> assertThat(item.type()).isEqualTo(NotificationType.DRIVER_APPLICATION_APPROVED));
        assertThat(sender.sent()).singleElement().satisfies(sent -> {
            assertThat(sent.token()).isEqualTo("applicant-phone");
            assertThat(sent.message().title()).isEqualTo("Candidature acceptée");
        });
    }

    @Test
    void aRejectedApplicantIsToldWithoutTheReasonOnTheLockScreen() throws Exception {
        registerApplicantPhone();

        decide("reject", "{\"reason\":\"Photo floue\",\"allowResubmission\":true}");

        await(() -> !sender.sent().isEmpty());
        assertThat(inbox()).singleElement().satisfies(item -> {
            assertThat(item.type()).isEqualTo(NotificationType.DRIVER_APPLICATION_REJECTED);
            assertThat(item.params()).containsEntry("reason", "Photo floue");
        });
        assertThat(sender.sent()).singleElement()
            .satisfies(sent -> assertThat(sent.message().body()).doesNotContain("Photo floue"));
    }

    @Test
    void aRiderIsToldOfEachChangeMadeToTheirAccountWithTheReasonOnlyInTheApp() throws Exception {
        registerApplicantPhone();
        decide("approve", "{}");
        decide("suspend", "{\"reason\":\"Plaintes\"}");
        decide("reactivate", "{}");
        decide("deactivate", "{\"reason\":\"Fraude\"}");

        await(() -> sender.sent().size() >= 4);
        assertThat(inbox()).extracting(Notification::type).containsExactlyInAnyOrder(
            NotificationType.DRIVER_APPLICATION_APPROVED, NotificationType.DRIVER_SUSPENDED,
            NotificationType.DRIVER_REACTIVATED, NotificationType.DRIVER_DEACTIVATED);
        assertThat(inbox()).anySatisfy(item -> assertThat(item.params()).containsEntry("reason", "Plaintes"));
        assertThat(sender.sent()).allSatisfy(sent ->
            assertThat(sent.message().body()).doesNotContain("Plaintes").doesNotContain("Fraude"));
    }

    @Test
    void anApplicantWhoLogsOutIsNoLongerPushed() throws Exception {
        registerApplicantPhone();
        mockMvc.perform(delete(APPLICANT_DEVICE).header("Authorization", token(TokenPurpose.ONBOARDING)))
            .andExpect(status().isNoContent());

        decide("approve", "{}");

        await(() -> !inbox().isEmpty());
        Thread.sleep(300);
        assertThat(sender.sent()).isEmpty();
    }

    @Test
    void theApplicantRouteOnlyTakesAnApplicantToken() throws Exception {
        mockMvc.perform(delete(APPLICANT_DEVICE)).andExpect(status().isUnauthorized());
        mockMvc.perform(delete(APPLICANT_DEVICE).header("Authorization", token(TokenPurpose.ACCESS)))
            .andExpect(status().isUnauthorized());
    }
}
