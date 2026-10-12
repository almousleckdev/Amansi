package com.amansi.identityinfrastructure.infrastructure;

import java.time.Instant;

record OrangeAccessToken(String value, Instant refreshAt) {

    boolean isUsableAt(Instant moment) {
        return moment.isBefore(refreshAt);
    }
}
