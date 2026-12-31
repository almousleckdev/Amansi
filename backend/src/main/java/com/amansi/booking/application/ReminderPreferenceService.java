package com.amansi.booking.application;

import com.amansi.booking.domain.ReminderPreferenceRepository;
import com.amansi.customeridentity.application.CustomerScoped;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class ReminderPreferenceService {

    private final ReminderPreferenceRepository preferences;
    private final BookingProgressQuery progress;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    ReminderPreferenceService(
            ReminderPreferenceRepository preferences, BookingProgressQuery progress, ApplicationEventPublisher events,
            Clock clock) {
        this.preferences = preferences;
        this.progress = progress;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public boolean areEnabled(UUID customerId) {
        return !preferences.areSwitchedOff(customerId);
    }

    @Transactional
    @CustomerScoped
    public void change(UUID customerId, boolean enabled) {
        if (enabled) {
            preferences.switchOn(customerId);
        } else {
            preferences.switchOff(customerId, clock.instant());
        }
        progress.currentOf(customerId).forEach(bookingId -> events.publishEvent(new BookingProgressed(bookingId)));
    }
}
