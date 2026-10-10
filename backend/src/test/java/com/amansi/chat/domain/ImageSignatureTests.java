package com.amansi.chat.domain;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class ImageSignatureTests {

    private static final byte[] JPEG = {(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, (byte) 0xE0, 0, 0, 0, 0, 0, 0, 0, 0};
    private static final byte[] PNG = {(byte) 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0};
    private static final byte[] WEBP = {0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 'W', 'E', 'B', 'P'};
    private static final byte[] TEXT = "<html>not an image</html>".getBytes();

    @Test
    void aRealImageMatchesItsDeclaredType() {
        assertThat(ImageSignature.matches("image/jpeg", JPEG)).isTrue();
        assertThat(ImageSignature.matches("image/png", PNG)).isTrue();
        assertThat(ImageSignature.matches("image/webp", WEBP)).isTrue();
        assertThat(ImageSignature.matches("IMAGE/PNG", PNG)).isTrue();
    }

    @Test
    void aFileThatLiesAboutItsTypeIsRejected() {
        assertThat(ImageSignature.matches("image/png", JPEG)).isFalse();
        assertThat(ImageSignature.matches("image/jpeg", TEXT)).isFalse();
        assertThat(ImageSignature.matches("image/webp", PNG)).isFalse();
    }

    @Test
    void anUnknownTypeOrAShortFileIsRejected() {
        assertThat(ImageSignature.matches("application/pdf", PNG)).isFalse();
        assertThat(ImageSignature.matches("image/png", new byte[] {(byte) 0x89, 0x50})).isFalse();
        assertThat(ImageSignature.matches("image/webp", new byte[] {0x52, 0x49, 0x46, 0x46})).isFalse();
    }
}
