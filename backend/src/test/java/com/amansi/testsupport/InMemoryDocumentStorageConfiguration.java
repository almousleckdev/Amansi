package com.amansi.testsupport;

import com.amansi.platform.storage.DocumentStorageService;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;

@TestConfiguration
public class InMemoryDocumentStorageConfiguration {

    @Bean
    @Primary
    DocumentStorageService inMemoryDocumentStorage() {
        return (ownerId, docType, file) -> "in-memory://%s/%s".formatted(docType, ownerId);
    }
}
