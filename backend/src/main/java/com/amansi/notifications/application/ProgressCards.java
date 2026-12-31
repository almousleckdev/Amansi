package com.amansi.notifications.application;

import com.amansi.notifications.domain.ProgressCard;

import java.util.Optional;
import java.util.UUID;

interface ProgressCards {

    Optional<UUID> customerOf(UUID id);

    Optional<ProgressCard> cardOf(UUID id, String language);
}
