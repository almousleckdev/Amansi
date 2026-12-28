package com.amansi.notifications.infrastructure;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.DefaultValue;

import java.security.GeneralSecurityException;
import java.security.KeyFactory;
import java.security.interfaces.ECPrivateKey;
import java.security.spec.PKCS8EncodedKeySpec;
import java.util.Base64;
import java.util.Optional;
import java.util.stream.Stream;

@ConfigurationProperties(prefix = "amansi.push.apple")
record ApplePushProperties(
    @DefaultValue("") String key,
    @DefaultValue("") String keyId,
    @DefaultValue("") String teamId,
    @DefaultValue("com.amansi.user") String customerAppId,
    @DefaultValue("com.amansi.rider") String riderAppId,
    @DefaultValue("https://api.push.apple.com") String productionUrl,
    @DefaultValue("https://api.sandbox.push.apple.com") String sandboxUrl) {

    private static final String PEM_LINES = "-----(BEGIN|END) PRIVATE KEY-----";
    private static final String LINE_BREAKS = "\\\\n|\\\\r|\\s";

    Optional<ApplePushSettings> settings() {
        var given = Stream.of(key, keyId, teamId).filter(value -> !value.isBlank()).count();
        if (given == 0) {
            return Optional.empty();
        }
        if (given < 3) {
            throw new IllegalStateException("Apple push needs its key, its key id and its team id together");
        }
        return Optional.of(new ApplePushSettings(privateKey(), keyId.strip(), teamId.strip()));
    }

    private ECPrivateKey privateKey() {
        var encoded = key.replaceAll(PEM_LINES, "").replaceAll(LINE_BREAKS, "");
        try {
            return (ECPrivateKey) KeyFactory.getInstance("EC")
                .generatePrivate(new PKCS8EncodedKeySpec(Base64.getDecoder().decode(encoded)));
        } catch (GeneralSecurityException | IllegalArgumentException unreadable) {
            throw new IllegalStateException("the Apple push key cannot be read, it must be the content of the .p8 file");
        }
    }

    @Override
    public String toString() {
        return "ApplePushProperties[keyId=" + keyId + "]";
    }
}
