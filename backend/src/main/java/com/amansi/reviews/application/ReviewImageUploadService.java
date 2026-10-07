package com.amansi.reviews.application;

import com.amansi.platform.storage.DocumentStorageService;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.Set;
import java.util.UUID;

@Service
public class ReviewImageUploadService {

    static final long MAX_BYTES = 5L * 1024 * 1024;
    static final String DOCUMENT_TYPE = "review_image";
    private static final Set<String> ACCEPTED_TYPES = Set.of("image/jpeg", "image/png", "image/webp");

    private final DocumentStorageService storage;

    public ReviewImageUploadService(DocumentStorageService storage) {
        this.storage = storage;
    }

    public String upload(UUID customerId, MultipartFile file) {
        if (file.isEmpty()) {
            throw new IllegalArgumentException("the photo is empty");
        }
        if (file.getSize() > MAX_BYTES) {
            throw new IllegalArgumentException("the photo must be 5 MB or smaller");
        }
        var type = file.getContentType();
        if (type == null || !ACCEPTED_TYPES.contains(type.toLowerCase())) {
            throw new IllegalArgumentException("the photo must be a JPEG, PNG or WebP image");
        }
        return storage.upload(customerId, DOCUMENT_TYPE, file);
    }
}
