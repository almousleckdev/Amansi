package com.amansi.storefront.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.storefront.application.NewsPreferenceService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/restaurant-news")
public class NewsPreferenceController {

    private final NewsPreferenceService preferences;

    NewsPreferenceController(NewsPreferenceService preferences) {
        this.preferences = preferences;
    }

    @GetMapping
    public NewsPreference read() {
        return new NewsPreference(preferences.isEnabled(currentCustomerId()));
    }

    @PutMapping
    public NewsPreference change(@Valid @RequestBody NewsPreference wanted) {
        preferences.change(currentCustomerId(), Boolean.TRUE.equals(wanted.enabled()));
        return read();
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
