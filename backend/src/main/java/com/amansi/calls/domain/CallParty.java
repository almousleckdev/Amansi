package com.amansi.calls.domain;

import java.util.UUID;

public record CallParty(CallRole role, UUID id) {
}
