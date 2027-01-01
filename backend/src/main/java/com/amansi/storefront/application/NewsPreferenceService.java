package com.amansi.storefront.application;

import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.storefront.domain.NewsRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class NewsPreferenceService {

    private final NewsRepository news;
    private final Clock clock;

    NewsPreferenceService(NewsRepository news, Clock clock) {
        this.news = news;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public boolean isEnabled(UUID customerId) {
        return !news.isSwitchedOff(customerId);
    }

    @Transactional
    @CustomerScoped
    public void change(UUID customerId, boolean enabled) {
        if (enabled) {
            news.switchOn(customerId);
        } else {
            news.switchOff(customerId, clock.instant());
        }
    }
}
