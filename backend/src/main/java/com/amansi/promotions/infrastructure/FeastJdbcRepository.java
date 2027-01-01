package com.amansi.promotions.infrastructure;

import com.amansi.promotions.domain.Feast;
import com.amansi.promotions.domain.FeastRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class FeastJdbcRepository implements FeastRepository {

    private static final String SELECT = "select id, code, name, starts_on, ends_on, confirmed_by, confirmed_at from promotions.feast";

    private final NamedParameterJdbcTemplate jdbc;

    FeastJdbcRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(adminJdbc);
    }

    @Override
    public List<Feast> findAll() {
        return jdbc.query(SELECT + " order by starts_on nulls last, name, id", FeastJdbcRepository::feastOf);
    }

    @Override
    public Optional<Feast> findById(UUID id) {
        return jdbc.query(SELECT + " where id = :id", new MapSqlParameterSource("id", id), FeastJdbcRepository::feastOf).stream().findFirst();
    }

    @Override
    public void insert(Feast feast, Instant now) {
        jdbc.update("""
            insert into promotions.feast (id, code, name, starts_on, ends_on, confirmed_by, confirmed_at, created_at, updated_at)
            values (:id, :code, :name, :startsOn, :endsOn, :confirmedBy, :confirmedAt, :now, :now)
            """, parameters(feast, now).addValue("code", feast.code()));
    }

    @Override
    public void update(Feast feast, Instant now) {
        jdbc.update("""
            update promotions.feast
            set name = :name, starts_on = :startsOn, ends_on = :endsOn, confirmed_by = :confirmedBy, confirmed_at = :confirmedAt, updated_at = :now
            where id = :id
            """, parameters(feast, now));
    }

    private static Feast feastOf(ResultSet rs, int rowNum) throws SQLException {
        var confirmedAt = rs.getTimestamp("confirmed_at");
        return new Feast(
            (UUID) rs.getObject("id"), rs.getString("code"), rs.getString("name"), rs.getObject("starts_on", LocalDate.class),
            rs.getObject("ends_on", LocalDate.class), (UUID) rs.getObject("confirmed_by"), confirmedAt == null ? null : confirmedAt.toInstant());
    }

    private static MapSqlParameterSource parameters(Feast feast, Instant now) {
        return new MapSqlParameterSource()
            .addValue("id", feast.id()).addValue("name", feast.name())
            .addValue("startsOn", feast.startsOn(), Types.DATE).addValue("endsOn", feast.endsOn(), Types.DATE)
            .addValue("confirmedBy", feast.confirmedBy(), Types.OTHER)
            .addValue("confirmedAt", feast.confirmedAt() == null ? null : OfferColumns.timestamp(feast.confirmedAt()), Types.TIMESTAMP)
            .addValue("now", OfferColumns.timestamp(now));
    }
}
