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
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class DriverMeControllerIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;
    @Autowired DriverAccountRepository accounts;
    @Autowired DriverProfileRepository profiles;

    private String bearer(UUID id, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(id, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @Test
    void anApprovedDriverSeesTheirProfileVehicleAndAvailability() throws Exception {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22375123401"), Instant.now());
        account.approve();
        var saved = accounts.save(account);
        var profile = DriverProfile.startFor(saved.id(), Instant.now());
        profile.updatePersonalInfo("Moussa", "Diarra", "Bamako", "Bamako");
        profile.updateDetails("ID-1", VehicleType.CAR, "BL 1234 MD", "Blanc");
        profile.attachDocument(DocumentType.PROFILE_PHOTO, "https://files/photo.jpg");
        profiles.save(profile);

        mockMvc.perform(get("/api/v1/driver/me").header("Authorization", bearer(saved.id(), ActorType.DRIVER)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.id").value(saved.id().toString()))
            .andExpect(jsonPath("$.phoneNumber").value("+22375123401"))
            .andExpect(jsonPath("$.firstName").value("Moussa"))
            .andExpect(jsonPath("$.lastName").value("Diarra"))
            .andExpect(jsonPath("$.status").value("APPROVED"))
            .andExpect(jsonPath("$.availability").value("OFFLINE"))
            .andExpect(jsonPath("$.vehicleType").value("CAR"))
            .andExpect(jsonPath("$.plateNumber").value("BL 1234 MD"))
            .andExpect(jsonPath("$.profilePhotoUrl").value("https://files/photo.jpg"));
    }

    @Test
    void aDriverWithoutAProfileStillGetsTheAccountPart() throws Exception {
        var saved = accounts.save(DriverAccount.registerViaPhone(PhoneNumber.of("+22375123402"), Instant.now()));

        mockMvc.perform(get("/api/v1/driver/me").header("Authorization", bearer(saved.id(), ActorType.DRIVER)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("PENDING_APPROVAL"))
            .andExpect(jsonPath("$.firstName").value(nullValue()))
            .andExpect(jsonPath("$.vehicleType").value(nullValue()));
    }

    @Test
    void onlyADriverTokenIsAccepted() throws Exception {
        mockMvc.perform(get("/api/v1/driver/me")).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/driver/me").header("Authorization", bearer(UUID.randomUUID(), ActorType.CUSTOMER)))
            .andExpect(status().isUnauthorized());
    }
}
