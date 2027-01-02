package com.amansi.loyalty.application;

import java.util.UUID;

public record ProgrammeChange(boolean active, int visitsNeeded, long minimumMinorUnits, UUID productId) {
}
