package com.amansi.testsupport;

import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.sharedkernel.PageRequest;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

public final class AccountInbox {

    private final AccountNotificationService notifications;
    private final UUID accountId;

    public AccountInbox(AccountNotificationService notifications, UUID accountId) {
        this.notifications = notifications;
        this.accountId = accountId;
    }

    public List<Notification> all() {
        return notifications.pageOf(accountId, new PageRequest(0, 50)).items();
    }

    public List<NotificationType> types() {
        return all().stream().map(Notification::type).toList();
    }

    public List<Notification> whenAtLeast(int count) {
        var deadline = Instant.now().plus(Duration.ofSeconds(10));
        while (all().size() < count && Instant.now().isBefore(deadline)) {
            pause(100);
        }
        return all();
    }

    public List<NotificationType> typesAfterAPause() {
        pause(500);
        return types();
    }

    private static void pause(long millis) {
        try {
            Thread.sleep(millis);
        } catch (InterruptedException interrupted) {
            Thread.currentThread().interrupt();
        }
    }
}
