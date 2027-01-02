package com.amansi.booking.application;

import com.amansi.booking.domain.ReminderPreferenceSystemRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.Collection;
import java.util.Set;
import java.util.UUID;

@NamedInterface
@Service
public class ReminderPreferenceQuery {

    private final ReminderPreferenceSystemRepository preferences;

    public ReminderPreferenceQuery(ReminderPreferenceSystemRepository preferences) {
        this.preferences = preferences;
    }

    public Set<UUID> switchedOffAmong(Collection<UUID> customerIds) {
        return preferences.switchedOffAmong(customerIds);
    }
}
