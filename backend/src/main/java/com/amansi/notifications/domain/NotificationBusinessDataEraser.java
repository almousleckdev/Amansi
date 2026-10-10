package com.amansi.notifications.domain;

import java.util.UUID;

public interface NotificationBusinessDataEraser {
    void eraseFor(UUID businessId);
}
