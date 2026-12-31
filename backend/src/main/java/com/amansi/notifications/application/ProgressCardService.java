package com.amansi.notifications.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.IphoneActivityDevice;
import com.amansi.notifications.domain.ProgressActivity;
import com.amansi.notifications.domain.ProgressActivityRepository;
import com.amansi.notifications.domain.ProgressCard;
import com.amansi.notifications.domain.ProgressSubject;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.api.SessionReplacedException;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.UUID;

@Service
public class ProgressCardService {

    private final ProgressCardCatalog cards;
    private final ProgressCardPusher pusher;
    private final ProgressActivityRepository activities;
    private final TokenService sessions;
    private final Clock clock;

    ProgressCardService(
            ProgressCardCatalog cards, ProgressCardPusher pusher, ProgressActivityRepository activities,
            TokenService sessions, Clock clock) {
        this.cards = cards;
        this.pusher = pusher;
        this.activities = activities;
        this.sessions = sessions;
        this.clock = clock;
    }

    public ProgressCard cardOf(UUID customerId, ProgressSubject subject, UUID id, String language) {
        requireOwn(customerId, subject, id);
        return cards.cardOf(subject, id, language).orElseThrow(ProgressCardService::notFound);
    }

    public void registerDevice(UUID customerId, AppleActivityToken token) {
        activities.saveDevice(new IphoneActivityDevice(customerId, token, sessionOf(customerId), clock.instant()));
    }

    public void registerActivity(UUID customerId, ProgressSubject subject, UUID id, AppleActivityToken token) {
        requireOwn(customerId, subject, id);
        activities.save(new ProgressActivity(id, customerId, token, sessionOf(customerId), clock.instant()));
        pusher.push(subject, id);
    }

    private String sessionOf(UUID customerId) {
        return sessions.currentSessionId(customerId, ActorType.CUSTOMER).orElseThrow(SessionReplacedException::new);
    }

    private void requireOwn(UUID customerId, ProgressSubject subject, UUID id) {
        cards.customerOf(subject, id).filter(customerId::equals).orElseThrow(ProgressCardService::notFound);
    }

    private static ResourceNotFoundException notFound() {
        return new ResourceNotFoundException("nothing to follow was found");
    }
}
