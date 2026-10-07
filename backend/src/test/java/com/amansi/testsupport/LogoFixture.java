package com.amansi.testsupport;

import org.springframework.mock.web.MockMultipartFile;

public final class LogoFixture {

    private LogoFixture() {
    }

    public static MockMultipartFile png() {
        return new MockMultipartFile("logo", "logo.png", "image/png", new byte[] {1, 2, 3});
    }
}
