package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.DocumentType;
import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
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
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.sql.Date;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(InMemoryDocumentStorageConfiguration.class)
class DriverDocumentsControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final AtomicInteger COUNTER = new AtomicInteger(6000);
    private static final String ENDPOINT = "/api/v1/driver/me/documents";

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;
    @Autowired DriverAccountRepository accounts;
    @Autowired DriverProfileRepository profiles;

    private final JdbcTemplate seed = new JdbcTemplate(
        new DriverManagerDataSource(postgres.getJdbcUrl(), "postgres", "postgres"));

    private String bearer(UUID id) {
        return "Bearer " + tokenService.issueAccessToken(id, ActorType.DRIVER, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private UUID rider(VehicleType vehicle) {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+2237513" + COUNTER.incrementAndGet()), Instant.now());
        account.approve();
        var saved = accounts.save(account);
        var profile = DriverProfile.startFor(saved.id(), Instant.now());
        profile.updatePersonalInfo("Moussa", "Diarra", "Bamako", "Bamako");
        profile.updateDetails("ID-1", vehicle, "BL 1234 MD", "Blanc");
        profile.attachDocument(DocumentType.NATIONAL_ID_FRONT, "in-memory://id-front");
        profile.attachDocument(DocumentType.NATIONAL_ID_BACK, "in-memory://id-back");
        profile.attachDocument(DocumentType.LICENSE_FRONT, "in-memory://license-front-old");
        profiles.save(profile);
        return saved.id();
    }

    private void expiry(UUID rider, DocumentType type, LocalDate date) {
        seed.update(
            "insert into driveridentity.driver_document_expiry (driver_id, document_type, expires_on, updated_at) values (?, ?, ?, now())",
            rider, type.name(), Date.valueOf(date));
    }

    private MockMultipartFile pdf() {
        return new MockMultipartFile("file", "licence.pdf", "application/pdf", new byte[] {1, 2});
    }

    @Test
    void theRiderSeesEveryRequiredDocumentWithItsState() throws Exception {
        var id = rider(VehicleType.CAR);
        expiry(id, DocumentType.LICENSE_FRONT, LocalDate.now().minusDays(3));

        mockMvc.perform(get(ENDPOINT).header("Authorization", bearer(id)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(4)))
            .andExpect(jsonPath("$[?(@.type=='LICENSE_FRONT')].status").value("EXPIRED"))
            .andExpect(jsonPath("$[?(@.type=='NATIONAL_ID_FRONT')].status").value("NO_EXPIRY_SET"))
            .andExpect(jsonPath("$[?(@.type=='NATIONAL_ID_FRONT')].renewable").value(false))
            .andExpect(jsonPath("$[?(@.type=='LICENSE_BACK')]").isEmpty())
            .andExpect(jsonPath("$[?(@.type=='VEHICLE_REGISTRATION')].status").value("MISSING"));
    }

    @Test
    void aBicycleRiderIsNotAskedForARegistration() throws Exception {
        var id = rider(VehicleType.BICYCLE);

        mockMvc.perform(get(ENDPOINT).header("Authorization", bearer(id)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[?(@.type=='VEHICLE_REGISTRATION')]").isEmpty());
    }

    @Test
    void aMotorcycleRiderIsNotAskedForARegistration() throws Exception {
        var id = rider(VehicleType.MOTORCYCLE);

        mockMvc.perform(get(ENDPOINT).header("Authorization", bearer(id)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[?(@.type=='LICENSE_FRONT')]").isNotEmpty())
            .andExpect(jsonPath("$[?(@.type=='VEHICLE_REGISTRATION')]").isEmpty());
    }

    @Test
    void aDocumentCloseToItsExpiryIsFlaggedAndOneFarAwayIsValid() throws Exception {
        var id = rider(VehicleType.CAR);
        expiry(id, DocumentType.LICENSE_FRONT, LocalDate.now().plusDays(10));

        mockMvc.perform(get(ENDPOINT).header("Authorization", bearer(id)))
            .andExpect(jsonPath("$[?(@.type=='LICENSE_FRONT')].status").value("EXPIRING_SOON"));

        seed.update("update driveridentity.driver_document_expiry set expires_on = ? where driver_id = ?", Date.valueOf(LocalDate.now().plusDays(400)), id);
        mockMvc.perform(get(ENDPOINT).header("Authorization", bearer(id)))
            .andExpect(jsonPath("$[?(@.type=='LICENSE_FRONT')].status").value("VALID"));
    }

    @Test
    void renewingAnExpiredLicenceReplacesTheFileSetsTheNewExpiryAndTellsSupport() throws Exception {
        var id = rider(VehicleType.CAR);
        expiry(id, DocumentType.LICENSE_FRONT, LocalDate.now().minusDays(3));
        var newExpiry = LocalDate.now().plusYears(2);

        mockMvc.perform(multipart(ENDPOINT + "/LICENSE_FRONT").file(pdf()).param("expiresOn", newExpiry.toString())
                .header("Authorization", bearer(id)))
            .andExpect(status().isNoContent());

        assertThat(profiles.findByAccountId(id).orElseThrow().documents().drivingLicenseFrontUrl())
            .isEqualTo("in-memory-sensitive://LICENSE_FRONT/" + id);
        mockMvc.perform(get(ENDPOINT).header("Authorization", bearer(id)))
            .andExpect(jsonPath("$[?(@.type=='LICENSE_FRONT')].status").value("VALID"))
            .andExpect(jsonPath("$[?(@.type=='LICENSE_FRONT')].expiresOn").value(newExpiry.toString()));
        assertThat(seed.queryForObject(
            "select count(*) from driveridentity.driver_support_request where driver_id = ? and message like 'Document renewed%'",
            Integer.class, id)).isEqualTo(1);
    }

    @Test
    void theIdentityCardCannotBeReplacedByTheRider() throws Exception {
        var id = rider(VehicleType.CAR);

        mockMvc.perform(multipart(ENDPOINT + "/NATIONAL_ID_FRONT").file(pdf())
                .param("expiresOn", LocalDate.now().plusYears(2).toString()).header("Authorization", bearer(id)))
            .andExpect(status().isUnprocessableEntity());
    }

    @Test
    void anExpiryDateInThePastOrAFileThatIsNotAnImageOrPdfIsRefused() throws Exception {
        var id = rider(VehicleType.CAR);

        mockMvc.perform(multipart(ENDPOINT + "/LICENSE_FRONT").file(pdf())
                .param("expiresOn", LocalDate.now().minusDays(1).toString()).header("Authorization", bearer(id)))
            .andExpect(status().isUnprocessableEntity());
        var text = new MockMultipartFile("file", "x.txt", "text/plain", new byte[] {1});
        mockMvc.perform(multipart(ENDPOINT + "/LICENSE_FRONT").file(text)
                .param("expiresOn", LocalDate.now().plusYears(1).toString()).header("Authorization", bearer(id)))
            .andExpect(status().isUnprocessableEntity());
    }

    @Test
    void theRiderCanSetTheExpiryDateOfADocumentThatWasAlreadyUploaded() throws Exception {
        var id = rider(VehicleType.CAR);
        var date = LocalDate.now().plusYears(1);

        mockMvc.perform(put(ENDPOINT + "/LICENSE_FRONT/expiry").header("Authorization", bearer(id))
                .contentType(MediaType.APPLICATION_JSON).content("{\"expiresOn\":\"" + date + "\"}"))
            .andExpect(status().isNoContent());
        mockMvc.perform(put(ENDPOINT + "/LICENSE_BACK/expiry").header("Authorization", bearer(id))
                .contentType(MediaType.APPLICATION_JSON).content("{\"expiresOn\":\"" + date + "\"}"))
            .andExpect(status().isUnprocessableEntity());
    }

    @Test
    void theEndpointsNeedARiderToken() throws Exception {
        mockMvc.perform(get(ENDPOINT)).andExpect(status().isUnauthorized());
    }
}
