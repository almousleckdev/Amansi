package com.amansi.testsupport;

import com.amansi.platform.storage.AudioStorageService;
import com.amansi.platform.storage.DocumentStorageService;
import org.jspecify.annotations.Nullable;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.web.multipart.MultipartFile;

import java.time.Duration;
import java.util.UUID;

@TestConfiguration
public class InMemoryDocumentStorageConfiguration {

    @Bean
    @Primary
    DocumentStorageService inMemoryDocumentStorage() {
        return new InMemoryDocumentStorageService();
    }

    @Bean
    @Primary
    AudioStorageService inMemoryAudioStorage() {
        return (ownerId, docType, file) -> "in-memory://%s/%s.m4a".formatted(docType, ownerId);
    }

    private static final class InMemoryDocumentStorageService implements DocumentStorageService {
        @Override
        public String upload(UUID ownerId, String docType, MultipartFile file) {
            return "in-memory://%s/%s".formatted(docType, ownerId);
        }

        @Override
        public String uploadSensitive(UUID ownerId, String docType, MultipartFile file) {
            return "in-memory-sensitive://%s/%s".formatted(docType, ownerId);
        }

        @Override
        public @Nullable String signedUrlFor(@Nullable String storedReference, Duration ttl) {
            if (storedReference == null || !storedReference.startsWith("in-memory-sensitive://")) {
                return storedReference;
            }
            return storedReference + "?signed=true";
        }
    }
}
