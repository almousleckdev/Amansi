package com.amansi.storefront.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
class NewsJob {

    private static final Logger LOG = LoggerFactory.getLogger(NewsJob.class);

    private final NewsService news;

    NewsJob(NewsService news) {
        this.news = news;
    }

    @Scheduled(fixedDelayString = "${amansi.news.scan-interval:PT30S}")
    void runOnce() {
        try {
            news.tellCustomers();
        } catch (RuntimeException exception) {
            LOG.warn("telling customers about restaurants failed", exception);
        }
    }
}
