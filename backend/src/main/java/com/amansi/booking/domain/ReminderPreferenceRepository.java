package com.amansi.booking.domain;

import java.time.Instant;
import java.util.UUID;

public interface ReminderPreferenceRepository {

    boolean areSwitchedOff(UUID customerId);

    void switchOff(UUID customerId, Instant now);

    void switchOn(UUID customerId);
}
