package com.amansi.storefront.domain;

import java.time.Instant;
import java.util.UUID;

public record SentNews(NewsKind kind, UUID subjectId, Instant sentAt) {
}
