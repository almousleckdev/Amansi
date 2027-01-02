package com.amansi.booking.domain;

import java.util.Collection;
import java.util.Set;
import java.util.UUID;

public interface ReminderPreferenceSystemRepository {

    Set<UUID> switchedOffAmong(Collection<UUID> customerIds);
}
