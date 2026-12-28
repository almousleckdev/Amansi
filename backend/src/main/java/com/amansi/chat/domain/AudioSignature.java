package com.amansi.chat.domain;

public final class AudioSignature {

    public static final int BYTES = 8;

    private AudioSignature() {
    }

    public static boolean matches(String contentType, byte[] header) {
        return switch (contentType) {
            case "audio/mp4", "audio/m4a", "audio/x-m4a" -> hasAt(header, 4, 'f', 't', 'y', 'p');
            case "audio/webm" -> hasAt(header, 0, 0x1A, 0x45, 0xDF, 0xA3);
            case "audio/ogg" -> hasAt(header, 0, 'O', 'g', 'g', 'S');
            default -> false;
        };
    }

    private static boolean hasAt(byte[] header, int offset, int... expected) {
        if (header.length < offset + expected.length) {
            return false;
        }
        for (var index = 0; index < expected.length; index++) {
            if ((header[offset + index] & 0xFF) != expected[index]) {
                return false;
            }
        }
        return true;
    }
}
