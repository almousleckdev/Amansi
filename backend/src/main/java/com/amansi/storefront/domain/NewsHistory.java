package com.amansi.storefront.domain;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.util.List;
import java.util.UUID;

public record NewsHistory(List<SentNews> sent) {

    private static final Duration WEEK = Duration.ofDays(7);

    public boolean allows(NewsKind kind, Instant now, ZoneId zone) {
        var today = now.atZone(zone).toLocalDate();
        var thisWeek = sent.stream().filter(news -> news.kind() == kind && news.sentAt().isAfter(now.minus(WEEK))).count();
        return thisWeek < kind.perWeek() && sent.stream().noneMatch(news -> news.sentAt().atZone(zone).toLocalDate().equals(today));
    }

    public boolean alreadyTold(UUID subjectId) {
        return sent.stream().anyMatch(news -> news.subjectId().equals(subjectId));
    }
}
