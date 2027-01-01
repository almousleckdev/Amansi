package com.amansi.storefront.application;

import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.storefront.domain.NewsRepository;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class NewsCustomerDeletionListener {

    private final NewsRepository news;

    NewsCustomerDeletionListener(NewsRepository news) {
        this.news = news;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        news.eraseFor(event.customerId());
    }
}
