package com.amansi.platform.storage;

import org.springframework.web.multipart.MultipartFile;

import java.util.UUID;

public interface DocumentStorageService {
    String upload(UUID ownerId, String docType, MultipartFile file);
}
