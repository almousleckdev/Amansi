package com.amansi.platform.storage;

import com.amansi.platform.api.DomainException;
import org.springframework.web.multipart.MultipartFile;

import java.util.Set;

public final class ImageUpload {

    private static final Set<String> ACCEPTED_TYPES = Set.of("image/jpeg", "image/png", "image/webp");

    private ImageUpload() {
    }

    public static void require(MultipartFile file, String what) {
        if (file == null || file.isEmpty() || file.getContentType() == null || !ACCEPTED_TYPES.contains(file.getContentType())) {
            throw new DomainException("the " + what + " must be a JPG, PNG or WebP image");
        }
    }
}
