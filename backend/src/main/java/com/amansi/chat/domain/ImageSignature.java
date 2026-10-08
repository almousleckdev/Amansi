package com.amansi.chat.domain;

public final class ImageSignature {

    private ImageSignature() {
    }

    public static boolean matches(String contentType, byte[] header) {
        return switch (contentType.toLowerCase()) {
            case "image/jpeg" -> startsWith(header, 0xFF, 0xD8, 0xFF);
            case "image/png" -> startsWith(header, 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A);
            case "image/webp" -> startsWith(header, 0x52, 0x49, 0x46, 0x46) && header.length >= 12
                && header[8] == 'W' && header[9] == 'E' && header[10] == 'B' && header[11] == 'P';
            default -> false;
        };
    }

    private static boolean startsWith(byte[] header, int... expected) {
        if (header.length < expected.length) {
            return false;
        }
        for (var index = 0; index < expected.length; index++) {
            if ((header[index] & 0xFF) != expected[index]) {
                return false;
            }
        }
        return true;
    }
}
