package com.amansi.platform.storage;

import org.springframework.web.multipart.MultipartFile;

import java.util.UUID;

public interface AudioStorageService {

    String uploadAudio(UUID ownerId, String docType, MultipartFile file);
}
