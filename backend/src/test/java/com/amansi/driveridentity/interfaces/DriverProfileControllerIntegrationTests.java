package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.DocumentType;
import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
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
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(InMemoryDocumentStorageConfiguration.class)
class DriverProfileControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final AtomicInteger COUNTER = new AtomicInteger(7000);
    private static final String ENDPOINT = "/api/v1/driver/profile";

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;
    @Autowired DriverAccountRepository accounts;
    @Autowired DriverProfileRepository profiles;

    private String bearer(UUID id) {
        return "Bearer " + tokenService.issueAccessToken(id, ActorType.DRIVER, TokenPurpose.ONBOARDING, Duration.ofMinutes(15));
    }

    private UUID applicant() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+2237514" + COUNTER.incrementAndGet()), Instant.now());
        var saved = accounts.save(account);
        profiles.save(DriverProfile.startFor(saved.id(), Instant.now()));
        return saved.id();
    }

    @Test
    void uploadingTheNationalIdFrontReturnsASignedUrlAndStoresTheSensitiveReference() throws Exception {
        var id = applicant();
        var file = new MockMultipartFile("file", "id.jpg", "image/jpeg", new byte[] {1, 2, 3});

        mockMvc.perform(multipart(ENDPOINT + "/documents").file(file).param("type", "NATIONAL_ID_FRONT")
                .header("Authorization", bearer(id)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.url").value("in-memory-sensitive://NATIONAL_ID_FRONT/" + id + "?signed=true"));

        var stored = profiles.findByAccountId(id).orElseThrow().documents().nationalIdFrontUrl();
        assertThat(stored).isEqualTo("in-memory-sensitive://NATIONAL_ID_FRONT/" + id);
    }

    @Test
    void uploadingTheProfilePhotoIsNotTreatedAsSensitive() throws Exception {
        var id = applicant();
        var file = new MockMultipartFile("file", "me.jpg", "image/jpeg", new byte[] {1, 2, 3});

        mockMvc.perform(multipart(ENDPOINT + "/documents").file(file).param("type", "PROFILE_PHOTO")
                .header("Authorization", bearer(id)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.url").value("in-memory://PROFILE_PHOTO/" + id));
    }

    @Test
    void viewingTheProfileSignsEverySensitiveDocumentUrlButNotThePhoto() throws Exception {
        var id = applicant();
        var profile = profiles.findByAccountId(id).orElseThrow();
        profile.attachDocument(DocumentType.PROFILE_PHOTO, "in-memory://PROFILE_PHOTO/" + id);
        profile.attachDocument(DocumentType.NATIONAL_ID_FRONT, "in-memory-sensitive://NATIONAL_ID_FRONT/" + id);
        profiles.save(profile);

        mockMvc.perform(get(ENDPOINT).header("Authorization", bearer(id)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.profilePhotoUrl").value("in-memory://PROFILE_PHOTO/" + id))
            .andExpect(jsonPath("$.nationalIdFrontUrl").value("in-memory-sensitive://NATIONAL_ID_FRONT/" + id + "?signed=true"));
    }

    @Test
    void theEndpointsNeedADriverToken() throws Exception {
        mockMvc.perform(get(ENDPOINT)).andExpect(status().isUnauthorized());
    }

    @Test
    void aNewApplicantCanUploadADocumentBeforeFillingInAnythingElse() throws Exception {
        var account = accounts.save(
            DriverAccount.registerViaPhone(PhoneNumber.of("+2237514" + COUNTER.incrementAndGet()), Instant.now()));
        var file = new MockMultipartFile("file", "health.jpg", "image/jpeg", new byte[] {1, 2, 3});

        mockMvc.perform(multipart(ENDPOINT + "/documents").file(file).param("type", "HEALTH_CERTIFICATE")
                .header("Authorization", bearer(account.id())))
            .andExpect(status().isOk());

        mockMvc.perform(get(ENDPOINT).header("Authorization", bearer(account.id())))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.healthCertificateUrl")
                .value("in-memory-sensitive://HEALTH_CERTIFICATE/" + account.id() + "?signed=true"));
    }

    @Test
    void theApplicantDetailsAreSavedWithThePersonalInformation() throws Exception {
        var id = applicant();

        mockMvc.perform(personalInfo(id, """
                , "dateOfBirth": "1995-05-20", "workType": "FULL_TIME", "gender": null"""))
            .andExpect(status().isNoContent());

        mockMvc.perform(get(ENDPOINT).header("Authorization", bearer(id)))
            .andExpect(jsonPath("$.dateOfBirth").value("1995-05-20"))
            .andExpect(jsonPath("$.workType").value("FULL_TIME"))
            .andExpect(jsonPath("$.gender").value(nullValue()));
    }

    @Test
    void theProvinceMayBeLeftOut() throws Exception {
        var id = applicant();

        mockMvc.perform(put(ENDPOINT + "/personal-info").header("Authorization", bearer(id))
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"firstName": "Awa", "lastName": "Diarra", "city": "Bamako"}"""))
            .andExpect(status().isNoContent());

        assertThat(profiles.findByAccountId(id).orElseThrow().personalInfo().province()).isNull();
    }

    @Test
    void anApplicantUnderEighteenIsRefusedAndNothingIsSaved() throws Exception {
        var id = applicant();
        var tooYoung = LocalDate.now().minusYears(18).plusDays(2);

        mockMvc.perform(personalInfo(id, ", \"dateOfBirth\": \"" + tooYoung + "\""))
            .andExpect(status().is4xxClientError())
            .andExpect(jsonPath("$.code").value("DRIVER_UNDER_AGE"));

        assertThat(profiles.findByAccountId(id).orElseThrow().personalInfo()).isNull();
    }

    private MockHttpServletRequestBuilder personalInfo(UUID id, String extraFields) {
        return put(ENDPOINT + "/personal-info").header("Authorization", bearer(id))
            .contentType(MediaType.APPLICATION_JSON)
            .content("""
                {"firstName": "Awa", "lastName": "Diarra", "province": "Bamako", "city": "Bamako"%s}""".formatted(extraFields));
    }
}
