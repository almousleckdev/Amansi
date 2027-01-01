package com.amansi.storefront.infrastructure;

import com.amansi.storefront.domain.NewsRound;
import com.amansi.storefront.domain.NewsRoundRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcNewsRoundRepository implements NewsRoundRepository {

    private final JdbcTemplate jdbc;

    JdbcNewsRoundRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Optional<NewsRound> lockUnlessTaken() {
        return jdbc.query(
            "select started_at, last_customer_id, finished from storefront.news_round for update skip locked",
            (rs, row) -> new NewsRound(
                rs.getTimestamp("started_at").toInstant(), rs.getObject("last_customer_id", UUID.class), rs.getBoolean("finished")))
            .stream().findFirst();
    }

    @Override
    public void save(NewsRound round) {
        jdbc.update(
            "update storefront.news_round set started_at = ?, last_customer_id = ?, finished = ?",
            Timestamp.from(round.startedAt()), round.lastCustomerId(), round.finished());
    }
}
