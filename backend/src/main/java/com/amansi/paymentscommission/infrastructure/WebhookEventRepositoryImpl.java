package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.WebhookEventRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

@Repository
class WebhookEventRepositoryImpl implements WebhookEventRepository {

    private final JdbcTemplate admin;

    WebhookEventRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate admin) {
        this.admin = admin;
    }

    @Override
    public boolean recordIfNew(String providerEventId, String eventType, Instant now) {
        return admin.update("""
            insert into paymentscommission.payment_webhook_event (provider_event_id, event_type, received_at)
            values (?, ?, ?) on conflict (provider_event_id) do nothing
            """, providerEventId, eventType, Timestamp.from(now)) == 1;
    }

    @Override
    public void recordOutcome(String providerEventId, @Nullable UUID paymentId, String outcome) {
        admin.update("""
            update paymentscommission.payment_webhook_event set payment_id = ?, outcome = ?
            where provider_event_id = ?
            """, paymentId, outcome, providerEventId);
    }
}
