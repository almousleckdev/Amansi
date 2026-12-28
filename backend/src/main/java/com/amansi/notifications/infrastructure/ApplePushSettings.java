package com.amansi.notifications.infrastructure;

import java.security.interfaces.ECPrivateKey;

record ApplePushSettings(ECPrivateKey key, String keyId, String teamId) {

    @Override
    public String toString() {
        return "ApplePushSettings[keyId=" + keyId + "]";
    }
}
