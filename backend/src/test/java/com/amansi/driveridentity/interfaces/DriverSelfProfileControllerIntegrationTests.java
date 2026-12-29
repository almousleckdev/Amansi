package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.DocumentType;
import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.driveridentity.domain.DriverSubmissionState;
import com.amansi.driveridentity.domain.VehicleType;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.InMemoryDocumentStorageConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(InMemoryDocumentStorageConfiguration.class)
class DriverSelfProfileControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final AtomicInteger COUNTER = new AtomicInteger(5000);
    private static final String ENDPOINT = "/api/v1/driver/me/profile";
    private static final String CHANGES = """
        {"province":"Koulikoro","city":"Kati","vehicleColor":"Noir","emergencyName":"Aminata Diarra",
         "emergencyRelationship":"Sister","emergencyPhone":"+22370000001","emergencyAddress":"Kati, Rue 5"}""";

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;
    @Autowired DriverAccountRepository accounts;
    @Autowired DriverProfileRepository profiles;

    private String bearer(UUID id) {
        return "Bearer " + tokenService.issueAccessToken(id, ActorType.DRIVER, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private UUID approvedRiderWithSubmittedProfile() {
        var account = DriverAccount.registerViaPhone(
            PhoneNumber.of("+2237512" + COUNTER.incrementAndGet()), Instant.now());
        account.approve();
        var saved = accounts.save(account);
        var draft = DriverProfile.startFor(saved.id(), Instant.now());
        draft.updatePersonalInfo("Moussa", "Diarra", "Bamako", "Bamako");
        draft.updateDetails("ID-1", VehicleType.CAR, "BL 1234 MD", "Blanc");
        draft.updateEmergencyContact("Old Contact", "Friend", "+22370000009", null);
        draft.attachDocument(DocumentType.PROFILE_PHOTO, "in-memory://PROFILE_PHOTO/old");
        var profile = DriverProfile.reconstitute(
            draft.id(), draft.driverAccountId(), draft.createdAt(), draft.personalInfo(), draft.applicantDetails(),
            draft.vehicleDetails(),
            draft.documents(), draft.emergencyContact(), draft.marketingPreferences(), draft.legalConsents(),
            new DriverSubmissionState(true, Instant.now()));
        profiles.save(profile);
        return saved.id();
    }

    @Test
    void anApprovedRiderSeesTheirEditableAndReadOnlyDetails() throws Exception {
        var rider = approvedRiderWithSubmittedProfile();

        mockMvc.perform(get(ENDPOINT).header("Authorization", bearer(rider)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.firstName").value("Moussa"))
            .andExpect(jsonPath("$.plateNumber").value("BL 1234 MD"))
            .andExpect(jsonPath("$.vehicleColor").value("Blanc"))
            .andExpect(jsonPath("$.emergencyName").value("Old Contact"))
            .andExpect(jsonPath("$.status").value("APPROVED"));
    }

    @Test
    void theRiderCanChangeTheirLocationVehicleColourAndEmergencyContactAfterApproval() throws Exception {
        var rider = approvedRiderWithSubmittedProfile();

        mockMvc.perform(put(ENDPOINT).header("Authorization", bearer(rider)).contentType(MediaType.APPLICATION_JSON).content(CHANGES))
            .andExpect(status().isNoContent());

        var profile = profiles.findByAccountId(rider).orElseThrow();
        assertThat(profile.personalInfo().city()).isEqualTo("Kati");
        assertThat(profile.personalInfo().province()).isEqualTo("Koulikoro");
        assertThat(profile.vehicleDetails().color()).isEqualTo("Noir");
        assertThat(profile.emergencyContact().name()).isEqualTo("Aminata Diarra");
    }

    @Test
    void savingWithoutAProvinceKeepsTheOneOnFile() throws Exception {
        var id = approvedRiderWithSubmittedProfile();
        var before = profiles.findByAccountId(id).orElseThrow().personalInfo().province();

        mockMvc.perform(put(ENDPOINT).header("Authorization", bearer(id)).contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"city":"Kati","emergencyName":"Aminata Diarra","emergencyRelationship":"Soeur",
                     "emergencyPhone":"+22376000001"}"""))
            .andExpect(status().isNoContent());

        var personal = profiles.findByAccountId(id).orElseThrow().personalInfo();
        assertThat(personal.city()).isEqualTo("Kati");
        assertThat(personal.province()).isEqualTo(before);
    }

    @Test
    void theVettedFieldsCannotBeChangedThroughThisEndpoint() throws Exception {
        var rider = approvedRiderWithSubmittedProfile();

        mockMvc.perform(put(ENDPOINT).header("Authorization", bearer(rider)).contentType(MediaType.APPLICATION_JSON)
                .content(CHANGES.replace("\"city\"", "\"firstName\":\"Hacker\",\"plateNumber\":\"ZZ 9\",\"city\"")))
            .andExpect(status().isNoContent());

        var profile = profiles.findByAccountId(rider).orElseThrow();
        assertThat(profile.personalInfo().firstName()).isEqualTo("Moussa");
        assertThat(profile.vehicleDetails().plateNumber()).isEqualTo("BL 1234 MD");
        assertThat(profile.vehicleDetails().vehicleType()).isEqualTo(VehicleType.CAR);
    }

    @Test
    void blankRequiredFieldsAreRefused() throws Exception {
        var rider = approvedRiderWithSubmittedProfile();

        mockMvc.perform(put(ENDPOINT).header("Authorization", bearer(rider)).contentType(MediaType.APPLICATION_JSON)
                .content(CHANGES.replace("Kati", " ")))
            .andExpect(status().isBadRequest());
    }

    @Test
    void theRiderCanReplaceTheirProfilePhoto() throws Exception {
        var rider = approvedRiderWithSubmittedProfile();
        var photo = new MockMultipartFile("photo", "me.jpg", "image/jpeg", new byte[] {1, 2, 3});

        mockMvc.perform(multipart(ENDPOINT + "/photo").file(photo).header("Authorization", bearer(rider)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.url").value("in-memory://PROFILE_PHOTO/" + rider));

        assertThat(profiles.findByAccountId(rider).orElseThrow().documents().profilePhotoUrl())
            .isEqualTo("in-memory://PROFILE_PHOTO/" + rider);
    }

    @Test
    void aFileThatIsNotAnImageIsRefusedAsAPhoto() throws Exception {
        var rider = approvedRiderWithSubmittedProfile();
        var notAnImage = new MockMultipartFile("photo", "doc.pdf", "application/pdf", new byte[] {1});

        mockMvc.perform(multipart(ENDPOINT + "/photo").file(notAnImage).header("Authorization", bearer(rider)))
            .andExpect(status().isUnprocessableEntity());
    }

    @Test
    void theEndpointsNeedARiderToken() throws Exception {
        mockMvc.perform(get(ENDPOINT)).andExpect(status().isUnauthorized());
    }
}
