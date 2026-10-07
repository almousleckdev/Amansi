package com.amansi.reviews.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.testsupport.InMemoryDocumentStorageConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(InMemoryDocumentStorageConfiguration.class)
class ReviewImageControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String UPLOAD = "/api/v1/customer/review-images";

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;

    private final UUID customerId = UUID.randomUUID();

    private String bearer(UUID id, ActorType type) {
        return "Bearer " + tokenService.issueTokenPair(id, type).accessToken();
    }

    private MockMultipartFile photo(String type, int bytes) {
        return new MockMultipartFile("file", "photo.jpg", type, new byte[bytes]);
    }

    @Test
    void aCustomerUploadsAPhotoAndGetsItsAddressBack() throws Exception {
        mockMvc.perform(multipart(UPLOAD).file(photo("image/jpeg", 2048)).header("Authorization", bearer(customerId, ActorType.CUSTOMER)))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.url").value("in-memory://review_image/" + customerId));
    }

    @Test
    void onlyACustomerCanUpload() throws Exception {
        mockMvc.perform(multipart(UPLOAD).file(photo("image/jpeg", 10))).andExpect(status().isUnauthorized());
        mockMvc.perform(multipart(UPLOAD).file(photo("image/jpeg", 10)).header("Authorization", bearer(UUID.randomUUID(), ActorType.DRIVER)))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void aFileThatIsNotAPhotoIsRefused() throws Exception {
        mockMvc.perform(multipart(UPLOAD).file(photo("application/pdf", 10)).header("Authorization", bearer(customerId, ActorType.CUSTOMER)))
            .andExpect(status().isBadRequest());
    }
}
