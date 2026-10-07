package com.amansi.platformadmin.application;

import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platform.storage.ImageUpload;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;

import java.util.UUID;

@Component
class CategoryMediaUploader {

    private static final String ICON_TYPE = "CATEGORY_ICON";
    private static final String IMAGE_TYPE = "CATEGORY_IMAGE";
    private static final String PRODUCT_LOGO_TYPE = "CATEGORY_LOGO";

    private final DocumentStorageService storageService;

    CategoryMediaUploader(DocumentStorageService storageService) {
        this.storageService = storageService;
    }

    String uploadIcon(MultipartFile file) {
        return upload(file, ICON_TYPE, "category icon");
    }

    String uploadImage(MultipartFile file) {
        return upload(file, IMAGE_TYPE, "category image");
    }

    String uploadProductLogo(MultipartFile file) {
        return upload(file, PRODUCT_LOGO_TYPE, "product category logo");
    }

    private String upload(MultipartFile file, String documentType, String what) {
        ImageUpload.require(file, what);
        var ownerId = AdminActorContext.current().map(ResolvedAdminActor::adminId).orElseGet(UUID::randomUUID);
        return storageService.upload(ownerId, documentType, file);
    }
}
