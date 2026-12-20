package com.amansi.platform.realtime;

import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.scheduling.concurrent.ThreadPoolTaskScheduler;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.util.List;

@Component
public class SocketSessionSweeper {

    private static final Logger LOG = LoggerFactory.getLogger(SocketSessionSweeper.class);
    private static final Duration CHECK_INTERVAL = Duration.ofSeconds(30);

    private final SocketRegistry registry;
    private final SocketTicketService tickets;
    private final List<SocketSessionObserver> observers;
    private final ThreadPoolTaskScheduler scheduler;

    SocketSessionSweeper(
            SocketRegistry registry, SocketTicketService tickets, List<SocketSessionObserver> observers,
            @Qualifier("realtimeScheduler") ThreadPoolTaskScheduler scheduler) {
        this.registry = registry;
        this.tickets = tickets;
        this.observers = observers;
        this.scheduler = scheduler;
    }

    @PostConstruct
    void start() {
        scheduler.scheduleWithFixedDelay(this::sweepSafely, CHECK_INTERVAL);
    }

    public void sweep() {
        registry.authenticatedSessions().forEach((socketSessionId, identity) -> {
            if (tickets.isCurrent(identity)) {
                observers.forEach(observer -> observer.alive(identity, socketSessionId));
            } else {
                registry.terminate(socketSessionId);
                observers.forEach(observer -> observer.disconnected(identity, socketSessionId));
            }
        });
    }

    private void sweepSafely() {
        try {
            sweep();
        } catch (RuntimeException failure) {
            LOG.warn("the socket session sweep failed", failure);
        }
    }
}
