package com.amansi.identityinfrastructure.infrastructure;

final class CloudinaryAuthenticatedReference {
    private static final String PREFIX = "cld-auth:";

    private final String resourceType;
    private final String format;
    private final String publicId;

    private CloudinaryAuthenticatedReference(String resourceType, String format, String publicId) {
        this.resourceType = resourceType;
        this.format = format;
        this.publicId = publicId;
    }

    static CloudinaryAuthenticatedReference of(String resourceType, String format, String publicId) {
        return new CloudinaryAuthenticatedReference(resourceType, format, publicId);
    }

    static boolean isReference(String value) {
        return value != null && value.startsWith(PREFIX);
    }

    static CloudinaryAuthenticatedReference parse(String encoded) {
        var parts = encoded.substring(PREFIX.length()).split(":", 3);
        return new CloudinaryAuthenticatedReference(parts[0], parts[1], parts[2]);
    }

    String encode() {
        return PREFIX + resourceType + ":" + format + ":" + publicId;
    }

    String resourceType() {
        return resourceType;
    }

    String format() {
        return format;
    }

    String publicId() {
        return publicId;
    }
}
