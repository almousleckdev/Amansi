package com.amansi.booking.interfaces;

import com.amansi.booking.application.ReminderPreferenceService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/booking-reminders")
public class BookingReminderController {

    private final ReminderPreferenceService preferences;

    BookingReminderController(ReminderPreferenceService preferences) {
        this.preferences = preferences;
    }

    @GetMapping
    public BookingReminderPreference read() {
        return new BookingReminderPreference(preferences.areEnabled(currentCustomerId()));
    }

    @PutMapping
    public BookingReminderPreference change(@Valid @RequestBody BookingReminderPreference wanted) {
        preferences.change(currentCustomerId(), Boolean.TRUE.equals(wanted.enabled()));
        return read();
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
