package com.amansi.loyalty.infrastructure;

import com.amansi.loyalty.domain.GiftDish;
import com.amansi.loyalty.domain.LoyaltyFigures;
import com.amansi.loyalty.domain.LoyaltyProgramme;
import com.amansi.loyalty.domain.LoyaltyProgrammeRepository;
import com.amansi.loyalty.domain.LoyaltyRule;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Objects;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcLoyaltyProgrammeRepository implements LoyaltyProgrammeRepository {

    private static final String STILL_FILLING = """
        (select coalesce(bool_or(p.active or p.stopped_at > ?), false) from loyalty.programme p)
        """;

    private final JdbcTemplate jdbc;

    JdbcLoyaltyProgrammeRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Optional<LoyaltyProgramme> find() {
        return jdbc.query("select * from loyalty.programme", LoyaltyRows::programme).stream().findFirst();
    }

    @Override
    public void save(LoyaltyProgramme programme, UUID staffAccountId, Instant now) {
        var stoppedAt = programme.stoppedAt();
        jdbc.update(
            """
            insert into loyalty.programme
                (business_id, active, visits_needed, minimum_minor_units, currency, product_id, product_name, stopped_at,
                 updated_by, updated_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (business_id) do update set
                active = excluded.active, visits_needed = excluded.visits_needed,
                minimum_minor_units = excluded.minimum_minor_units, currency = excluded.currency,
                product_id = excluded.product_id, product_name = excluded.product_name,
                stopped_at = excluded.stopped_at, updated_by = excluded.updated_by, updated_at = excluded.updated_at
            """,
            programme.businessId(), programme.active(), programme.visitsNeeded(), programme.minimum().amountMinorUnits(),
            programme.minimum().currency().name(), programme.dish().productId(), programme.dish().name(),
            stoppedAt == null ? null : Timestamp.from(stoppedAt), staffAccountId, Timestamp.from(now));
    }

    @Override
    public LoyaltyFigures figures() {
        return Objects.requireNonNull(jdbc.queryForObject(
            """
            select (select count(*) from loyalty.card where completed_at is null) as open_cards,
                (select count(*) from loyalty.gift where used_at is not null) as gifts_given
            """,
            (rs, row) -> new LoyaltyFigures(rs.getLong("open_cards"), rs.getLong("gifts_given"))));
    }

    @Override
    public boolean isPromised(UUID productId, Instant now) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from loyalty.programme where active and product_id = ?)"
                + " or exists (select 1 from loyalty.gift where used_at is null and expires_at > ? and product_id = ?)"
                + " or (exists (select 1 from loyalty.card where completed_at is null and product_id = ?) and "
                + STILL_FILLING + ")",
            Boolean.class, productId, Timestamp.from(now), productId, productId,
            Timestamp.from(now.minus(LoyaltyRule.CARDS_OUTLIVE_THE_PROGRAMME))));
    }

    @Override
    public void replaceDish(UUID productId, GiftDish replacement, Instant now) {
        jdbc.update(
            "update loyalty.programme set product_id = ?, product_name = ?, updated_at = ? where product_id = ?",
            replacement.productId(), replacement.name(), Timestamp.from(now), productId);
        jdbc.update(
            "update loyalty.card set product_id = ?, product_name = ? where product_id = ? and completed_at is null",
            replacement.productId(), replacement.name(), productId);
        jdbc.update(
            "update loyalty.gift set product_id = ?, product_name = ? where product_id = ? and used_at is null",
            replacement.productId(), replacement.name(), productId);
    }
}
