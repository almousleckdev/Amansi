package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.platform.api.ProviderUnavailableException;
import com.amansi.platform.storage.DocumentStorageService;
import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;
import java.util.UUID;

@Service
public class CloudinaryStorageService implements DocumentStorageService {
    private static final Logger log = LoggerFactory.getLogger(CloudinaryStorageService.class);

    private final String cloudName;
    private final Cloudinary cloudinary;

    public CloudinaryStorageService(
            @Value("${amansi.cloudinary.cloud-name}") String cloudName,
            @Value("${amansi.cloudinary.api-key}") String apiKey,
            @Value("${amansi.cloudinary.api-secret}") String apiSecret) {
        this.cloudName = cloudName;
        this.cloudinary = new Cloudinary(ObjectUtils.asMap(
            "cloud_name", cloudName,
            "api_key", apiKey,
            "api_secret", apiSecret
        ));
    }

    @Override
    public String upload(UUID ownerId, String docType, MultipartFile file) {
        if (cloudName == null || cloudName.isBlank()) {
            throw new IllegalStateException("Cloudinary cloud name is not configured (amansi.cloudinary.cloud-name)");
        }

        try {
            Map<?, ?> uploadResult = cloudinary.uploader().upload(file.getBytes(), ObjectUtils.asMap(
                "folder", "amansi/driver/" + ownerId,
                "public_id", docType + "_" + System.currentTimeMillis(),
                "resource_type", "auto"
            ));
            return uploadResult.get("secure_url").toString();
        } catch (Exception e) {
            log.error("Cloudinary upload failed for owner={}, docType={}", ownerId, docType, e);
            throw new ProviderUnavailableException("document storage is unavailable, please try again", e);
        }
    }
}
