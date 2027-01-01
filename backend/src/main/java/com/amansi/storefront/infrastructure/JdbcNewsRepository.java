package com.amansi.storefront.infrastructure;

import com.amansi.storefront.domain.NewsHistory;
import com.amansi.storefront.domain.NewsKind;
import com.amansi.storefront.domain.NewsRepository;
import com.amansi.storefront.domain.SentNews;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

@Repository
class JdbcNewsRepository implements NewsRepository {

    private final JdbcTemplate jdbc;

    JdbcNewsRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public NewsHistory historyOf(UUID customerId) {
        return new NewsHistory(jdbc.query(
            "select kind, subject_id, sent_at from storefront.sent_news where customer_id = ?",
            (rs, row) -> new SentNews(
                NewsKind.valueOf(rs.getString("kind")), rs.getObject("subject_id", UUID.class), rs.getTimestamp("sent_at").toInstant()),
            customerId));
    }

    @Override
    public void record(UUID customerId, SentNews news) {
        jdbc.update(
            "insert into storefront.sent_news (customer_id, subject_id, kind, sent_at) values (?, ?, ?, ?)",
            customerId, news.subjectId(), news.kind().name(), Timestamp.from(news.sentAt()));
    }

    @Override
    public boolean isSwitchedOff(UUID customerId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from storefront.news_switched_off where customer_id = ?)", Boolean.class, customerId));
    }

    @Override
    public void switchOff(UUID customerId, Instant now) {
        jdbc.update(
            "insert into storefront.news_switched_off (customer_id, switched_off_at) values (?, ?) on conflict do nothing",
            customerId, Timestamp.from(now));
    }

    @Override
    public void switchOn(UUID customerId) {
        jdbc.update("delete from storefront.news_switched_off where customer_id = ?", customerId);
    }

    @Override
    public void eraseFor(UUID customerId) {
        jdbc.update("delete from storefront.sent_news where customer_id = ?", customerId);
        switchOn(customerId);
    }
}
