package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.platform.api.ProviderUnavailableException;
import com.amansi.platform.storage.AudioStorageService;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platform.storage.StoredFileRemover;
import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import org.jspecify.annotations.Nullable;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.time.Duration;
import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;
import java.util.regex.Pattern;

@Service
public class CloudinaryStorageService implements DocumentStorageService, AudioStorageService, StoredFileRemover {
    private static final Logger log = LoggerFactory.getLogger(CloudinaryStorageService.class);
    private static final String PLAYABLE_AUDIO_FORMAT = "m4a";
    private static final Pattern DELIVERY_URL =
        Pattern.compile("^https?://res\\.cloudinary\\.com/[^/]+/(image|video|raw)/upload/(?:v\\d+/)?(.+)$");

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
        var uploadResult = uploadToCloudinary(ownerId, docType, file, Map.of());
        return uploadResult.get("secure_url").toString();
    }

    @Override
    public String uploadAudio(UUID ownerId, String docType, MultipartFile file) {
        var uploadResult = uploadToCloudinary(
            ownerId, docType, file, Map.of("resource_type", "video", "format", PLAYABLE_AUDIO_FORMAT));
        return uploadResult.get("secure_url").toString();
    }

    @Override
    public String uploadSensitive(UUID ownerId, String docType, MultipartFile file) {
        var uploadResult = uploadToCloudinary(ownerId, docType, file, Map.of("type", "authenticated"));
        return CloudinaryAuthenticatedReference.of(
            uploadResult.get("resource_type").toString(),
            String.valueOf(uploadResult.get("format")),
            uploadResult.get("public_id").toString()
        ).encode();
    }

    private Map<?, ?> uploadToCloudinary(UUID ownerId, String docType, MultipartFile file, Map<String, Object> extraOptions) {
        requireConfigured();
        var options = new HashMap<String, Object>(Map.of(
            "folder", "amansi/driver/" + ownerId,
            "public_id", docType + "_" + System.currentTimeMillis(),
            "resource_type", "auto"
        ));
        options.putAll(extraOptions);
        try {
            return cloudinary.uploader().upload(file.getBytes(), options);
        } catch (Exception e) {
            log.error("Cloudinary upload failed for owner={}, docType={}", ownerId, docType, e);
            throw new ProviderUnavailableException("document storage is unavailable, please try again", e);
        }
    }

    @Override
    public @Nullable String signedUrlFor(@Nullable String storedReference, Duration ttl) {
        if (!CloudinaryAuthenticatedReference.isReference(storedReference)) {
            return storedReference;
        }
        var reference = CloudinaryAuthenticatedReference.parse(storedReference);
        try {
            return cloudinary.privateDownload(reference.publicId(), reference.format(), ObjectUtils.asMap(
                "resource_type", reference.resourceType(),
                "type", "authenticated",
                "attachment", false,
                "expires_at", Instant.now().plus(ttl).getEpochSecond()
            ));
        } catch (Exception e) {
            log.error("Cloudinary signed URL generation failed for publicId={}", reference.publicId(), e);
            throw new ProviderUnavailableException("document storage is unavailable, please try again", e);
        }
    }

    @Override
    public void remove(String url) {
        if (CloudinaryAuthenticatedReference.isReference(url)) {
            var reference = CloudinaryAuthenticatedReference.parse(url);
            destroy(reference.publicId(), reference.resourceType(), "authenticated");
            return;
        }
        var matcher = DELIVERY_URL.matcher(url);
        if (!matcher.matches()) {
            return;
        }
        var resourceType = matcher.group(1);
        var path = matcher.group(2);
        var publicId = resourceType.equals("raw") ? path : stripExtension(path);
        destroy(publicId, resourceType, "upload");
    }

    private void destroy(String publicId, String resourceType, String type) {
        try {
            cloudinary.uploader().destroy(publicId,
                ObjectUtils.asMap("resource_type", resourceType, "type", type, "invalidate", true));
        } catch (Exception e) {
            log.error("Cloudinary removal failed for publicId={}", publicId, e);
            throw new ProviderUnavailableException("document storage is unavailable, please try again", e);
        }
    }

    private void requireConfigured() {
        if (cloudName == null || cloudName.isBlank()) {
            throw new IllegalStateException("Cloudinary cloud name is not configured (amansi.cloudinary.cloud-name)");
        }
    }

    private static String stripExtension(String path) {
        var dot = path.lastIndexOf('.');
        return dot > path.lastIndexOf('/') ? path.substring(0, dot) : path;
    }
}
