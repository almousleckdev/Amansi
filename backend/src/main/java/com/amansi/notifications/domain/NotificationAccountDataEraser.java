package com.amansi.notifications.domain;

import java.util.UUID;

public interface NotificationAccountDataEraser {
    void eraseFor(UUID accountId);
}
