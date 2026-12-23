package com.amansi.customeridentity.interfaces;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.CustomerAccountStatus;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import tools.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.web.multipart.MultipartFile;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CustomerProfileControllerIntegrationTests extends PostgresRedisIntegrationTest {

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("amansi.security.jwt-secret", () -> "a".repeat(32));
    }

    @TestConfiguration
    static class FakeDocumentStorageConfig {
        @Bean
        @Primary
        DocumentStorageService documentStorageService() {
            return new DocumentStorageService() {
                @Override
                public String upload(UUID ownerId, String docType, MultipartFile file) {
                    return "in-memory://%s/%s".formatted(docType, ownerId);
                }

                @Override
                public String uploadSensitive(UUID ownerId, String docType, MultipartFile file) {
                    return "in-memory://%s/%s".formatted(docType, ownerId);
                }

                @Override
                public String signedUrlFor(String storedReference, Duration ttl) {
                    return storedReference;
                }
            };
        }
    }

    @Autowired
    MockMvc mockMvc;

    @Autowired
    ObjectMapper objectMapper;

    @Autowired
    TokenService tokenService;

    @Autowired
    CustomerAccountRepository accountRepository;

    private CustomerAccount persistedAccount(String phone) {
        return accountRepository.save(CustomerAccount.registerViaPhone(PhoneNumber.of(phone), Instant.now()));
    }

    @Autowired
    org.springframework.security.crypto.password.PasswordEncoder passwordEncoder;

    private CustomerAccount persistedAccountWithPassword(String phone, String password) {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of(phone), Instant.now());
        account.setPasswordHash(passwordEncoder.encode(password));
        return accountRepository.save(account);
    }

    private String accessTokenFor(CustomerAccount account) {
        return tokenService.issueAccessToken(account.id(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @Test
    void gettingTheProfileReturnsTheCurrentPhoneNameEmailAndAvatar() throws Exception {
        var account = persistedAccount("+22373000006");
        account.updateProfile("Aïcha", com.amansi.sharedkernel.Email.of("aicha@example.com"));
        accountRepository.save(account);

        mockMvc.perform(get("/api/v1/customer/account/profile")
                .header("Authorization", "Bearer " + accessTokenFor(account)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.phoneNumber").value("+22373000006"))
            .andExpect(jsonPath("$.name").value("Aïcha"))
            .andExpect(jsonPath("$.email").value("aicha@example.com"));
    }

    @Test
    void theProfileSaysWhetherAPasswordHasBeenSet() throws Exception {
        var withoutPassword = persistedAccount("+22373000007");
        var withPassword = persistedAccount("+22373000008");
        withPassword.setPasswordHash("{bcrypt}hash");
        accountRepository.save(withPassword);

        mockMvc.perform(get("/api/v1/customer/account/profile")
                .header("Authorization", "Bearer " + accessTokenFor(withoutPassword)))
            .andExpect(jsonPath("$.hasPassword").value(false));
        mockMvc.perform(get("/api/v1/customer/account/profile")
                .header("Authorization", "Bearer " + accessTokenFor(withPassword)))
            .andExpect(jsonPath("$.hasPassword").value(true));
    }

    @Test
    void gettingTheProfileRequiresAuthentication() throws Exception {
        mockMvc.perform(get("/api/v1/customer/account/profile"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void updatingTheProfileSetsNameAndEmailAndReturnsThem() throws Exception {
        var account = persistedAccount("+22373000001");

        mockMvc.perform(put("/api/v1/customer/account/profile")
                .header("Authorization", "Bearer " + accessTokenFor(account))
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new UpdateCustomerProfileRequest("Aïcha Traoré", "aicha@example.com"))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.name").value("Aïcha Traoré"))
            .andExpect(jsonPath("$.email").value("aicha@example.com"));
    }

    @Test
    void updatingTheProfileRequiresAuthentication() throws Exception {
        mockMvc.perform(put("/api/v1/customer/account/profile")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new UpdateCustomerProfileRequest("Name", null))))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void updatingTheProfileWithAMalformedEmailIsRejected() throws Exception {
        var account = persistedAccount("+22373000002");

        mockMvc.perform(put("/api/v1/customer/account/profile")
                .header("Authorization", "Bearer " + accessTokenFor(account))
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new UpdateCustomerProfileRequest(null, "not-an-email"))))
            .andExpect(status().isBadRequest());
    }

    @Test
    void replacingTheAvatarUploadsAndReturnsItsUrl() throws Exception {
        var account = persistedAccount("+22373000003");
        var avatar = new MockMultipartFile("avatar", "photo.png", "image/png", new byte[] {1, 2, 3});

        mockMvc.perform(multipart("/api/v1/customer/account/avatar")
                .file(avatar)
                .header("Authorization", "Bearer " + accessTokenFor(account)))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.avatarUrl").value("in-memory://CUSTOMER_AVATAR/" + account.id()));
    }

    @Test
    void replacingTheAvatarWithANonImageFileIsRejected() throws Exception {
        var account = persistedAccount("+22373000004");
        var notAnImage = new MockMultipartFile("avatar", "doc.pdf", "application/pdf", new byte[] {1});

        mockMvc.perform(multipart("/api/v1/customer/account/avatar")
                .file(notAnImage)
                .header("Authorization", "Bearer " + accessTokenFor(account)))
            .andExpect(status().isUnprocessableEntity());
    }

    @Test
    void deletingTheAccountMarksItDeleted() throws Exception {
        var account = persistedAccount("+22373000005");

        mockMvc.perform(post("/api/v1/customer/account/delete")
                .header("Authorization", "Bearer " + accessTokenFor(account))
                .contentType(MediaType.APPLICATION_JSON)
                .content("{}"))
            .andExpect(status().isNoContent());

        var reloaded = accountRepository.findById(account.id()).orElseThrow();
        assertThatAccountIsDeleted(reloaded);
    }

    @Test
    void deletingTheAccountWithAPasswordRefusesAWrongPasswordAndKeepsTheAccount() throws Exception {
        var account = persistedAccountWithPassword("+22373000098", "Secret123!");

        mockMvc.perform(post("/api/v1/customer/account/delete")
                .header("Authorization", "Bearer " + accessTokenFor(account))
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"password\":\"wrong\"}"))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.code").value("PASSWORD_CONFIRMATION_FAILED"));

        org.assertj.core.api.Assertions.assertThat(accountRepository.findById(account.id()).orElseThrow().status())
            .isNotEqualTo(CustomerAccountStatus.DELETED);
    }

    @Test
    void deletingTheAccountWithAPasswordAcceptsTheRightPassword() throws Exception {
        var account = persistedAccountWithPassword("+22373000099", "Secret123!");

        mockMvc.perform(post("/api/v1/customer/account/delete")
                .header("Authorization", "Bearer " + accessTokenFor(account))
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"password\":\"Secret123!\"}"))
            .andExpect(status().isNoContent());

        assertThatAccountIsDeleted(accountRepository.findById(account.id()).orElseThrow());
    }

    private static void assertThatAccountIsDeleted(CustomerAccount account) {
        org.assertj.core.api.Assertions.assertThat(account.status()).isEqualTo(CustomerAccountStatus.DELETED);
    }

    @Test
    void deletingTheAccountRequiresAuthentication() throws Exception {
        mockMvc.perform(post("/api/v1/customer/account/delete").contentType(MediaType.APPLICATION_JSON).content("{}"))
            .andExpect(status().isUnauthorized());
    }
}
