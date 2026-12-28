package com.amansi.platform.api;

import jakarta.servlet.http.HttpServletRequest;

import java.io.IOException;

public final class BoundedBody {

    private static final String TOO_LARGE = "the webhook body is too large";

    private BoundedBody() {
    }

    public static byte[] read(HttpServletRequest request, int maxBytes) throws IOException {
        if (request.getContentLengthLong() > maxBytes) {
            throw new PayloadTooLargeException(TOO_LARGE);
        }
        var body = request.getInputStream().readNBytes(maxBytes + 1);
        if (body.length > maxBytes) {
            throw new PayloadTooLargeException(TOO_LARGE);
        }
        return body;
    }
}
