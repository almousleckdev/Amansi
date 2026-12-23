package com.amansi.platform.storage;

import org.jspecify.annotations.Nullable;
import org.springframework.web.multipart.MultipartFile;

import java.time.Duration;
import java.util.UUID;

public interface DocumentStorageService {
    String upload(UUID ownerId, String docType, MultipartFile file);

    String uploadSensitive(UUID ownerId, String docType, MultipartFile file);

    @Nullable String signedUrlFor(@Nullable String storedReference, Duration ttl);
}
