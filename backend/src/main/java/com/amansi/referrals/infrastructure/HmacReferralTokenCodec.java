package com.amansi.referrals.infrastructure;

import com.amansi.referrals.domain.ReferralTokenCodec;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.util.Arrays;
import java.util.Base64;
import java.util.Optional;
import java.util.UUID;

class HmacReferralTokenCodec implements ReferralTokenCodec {

    private static final String ALGORITHM = "HmacSHA256";
    private static final String KEY_CONTEXT = "amansi-referral-token-v1";
    private static final int ID_BYTES = 16;
    private static final int PROOF_BYTES = 24;
    private static final Base64.Encoder ENCODER = Base64.getUrlEncoder().withoutPadding();
    private static final Base64.Decoder DECODER = Base64.getUrlDecoder();

    private final SecretKeySpec key;

    HmacReferralTokenCodec(String secret) {
        this.key = new SecretKeySpec(hmac(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), ALGORITHM), KEY_CONTEXT.getBytes(StandardCharsets.UTF_8)), ALGORITHM);
    }

    @Override
    public String tokenFor(UUID invitationId) {
        var id = ByteBuffer.allocate(ID_BYTES).putLong(invitationId.getMostSignificantBits()).putLong(invitationId.getLeastSignificantBits()).array();
        var token = ByteBuffer.allocate(ID_BYTES + PROOF_BYTES).put(id).put(proofOf(id)).array();
        return ENCODER.encodeToString(token);
    }

    @Override
    public Optional<UUID> invitationIdOf(String token) {
        var trimmed = token.trim();
        byte[] bytes;
        try {
            bytes = DECODER.decode(trimmed);
        } catch (IllegalArgumentException malformed) {
            return Optional.empty();
        }
        if (bytes.length != ID_BYTES + PROOF_BYTES || !ENCODER.encodeToString(bytes).equals(trimmed)) {
            return Optional.empty();
        }
        var id = Arrays.copyOfRange(bytes, 0, ID_BYTES);
        var proof = Arrays.copyOfRange(bytes, ID_BYTES, bytes.length);
        if (!MessageDigest.isEqual(proof, proofOf(id))) {
            return Optional.empty();
        }
        var buffer = ByteBuffer.wrap(id);
        return Optional.of(new UUID(buffer.getLong(), buffer.getLong()));
    }

    private byte[] proofOf(byte[] id) {
        return Arrays.copyOf(hmac(key, id), PROOF_BYTES);
    }

    private static byte[] hmac(SecretKeySpec key, byte[] data) {
        try {
            var mac = Mac.getInstance(ALGORITHM);
            mac.init(key);
            return mac.doFinal(data);
        } catch (GeneralSecurityException failure) {
            throw new IllegalStateException("the referral token could not be signed", failure);
        }
    }
}
