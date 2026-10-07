package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.DeliveryOffer;
import com.amansi.deliverydispatch.domain.DeliveryOfferRepository;
import com.amansi.deliverydispatch.domain.OfferStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.HashSet;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Repository
class JdbcDeliveryOfferRepository implements DeliveryOfferRepository {

    private static final String SELECT = """
        select id, delivery_task_id, driver_id, status, pickup_distance_meters, offered_at, expires_at, responded_at
        from deliverydispatch.delivery_offer
        """;

    private static final RowMapper<DeliveryOffer> MAPPER = (rs, rowNum) -> {
        var responded = rs.getTimestamp("responded_at");
        return DeliveryOffer.reconstitute(
            rs.getObject("id", UUID.class), rs.getObject("delivery_task_id", UUID.class),
            rs.getObject("driver_id", UUID.class), OfferStatus.valueOf(rs.getString("status")),
            rs.getLong("pickup_distance_meters"), rs.getTimestamp("offered_at").toInstant(),
            rs.getTimestamp("expires_at").toInstant(), responded == null ? null : responded.toInstant());
    };

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    JdbcDeliveryOfferRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public void insert(DeliveryOffer offer) {
        jdbc.update("""
            insert into deliverydispatch.delivery_offer (
                id, delivery_task_id, driver_id, status, pickup_distance_meters, offered_at, expires_at, responded_at)
            values (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            offer.id(), offer.deliveryTaskId(), offer.driverId(), offer.status().name(),
            offer.pickupDistanceMeters(), Timestamp.from(offer.offeredAt()), Timestamp.from(offer.expiresAt()),
            offer.respondedAt() == null ? null : Timestamp.from(offer.respondedAt()));
    }

    @Override
    public void save(DeliveryOffer offer) {
        jdbc.update(
            "update deliverydispatch.delivery_offer set status = ?, responded_at = ? where id = ?",
            offer.status().name(), offer.respondedAt() == null ? null : Timestamp.from(offer.respondedAt()),
            offer.id());
    }

    @Override
    public Optional<DeliveryOffer> findByIdForUpdate(UUID id) {
        return jdbc.query(SELECT + "where id = ? for update", MAPPER, id).stream().findFirst();
    }

    @Override
    public Optional<DeliveryOffer> findPendingByDriver(UUID driverId, Instant now) {
        return jdbc.query(
                SELECT + "where driver_id = ? and status = 'PENDING' and expires_at > ?",
                MAPPER, driverId, Timestamp.from(now))
            .stream().findFirst();
    }

    @Override
    public boolean hasPendingFor(UUID deliveryTaskId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from deliverydispatch.delivery_offer where delivery_task_id = ? and status = 'PENDING')",
            Boolean.class, deliveryTaskId));
    }

    @Override
    public Set<UUID> driversHoldingAnOfferAmong(Collection<UUID> driverIds, Instant now) {
        if (driverIds.isEmpty()) {
            return Set.of();
        }
        return new HashSet<>(named.queryForList("""
            select driver_id from deliverydispatch.delivery_offer
            where driver_id in (:drivers) and status = 'PENDING' and expires_at > :now
            """, new MapSqlParameterSource("drivers", driverIds).addValue("now", Timestamp.from(now)), UUID.class));
    }

    @Override
    public Set<UUID> driversOfferedTo(UUID deliveryTaskId) {
        return new HashSet<>(jdbc.queryForList(
            "select driver_id from deliverydispatch.delivery_offer where delivery_task_id = ?",
            UUID.class, deliveryTaskId));
    }

    @Override
    public int expireDue(Instant now) {
        return jdbc.update("""
            update deliverydispatch.delivery_offer set status = 'EXPIRED', responded_at = ?
            where status = 'PENDING' and expires_at <= ?
            """, Timestamp.from(now), Timestamp.from(now));
    }

    @Override
    public void withdrawOthers(UUID deliveryTaskId, UUID acceptedOfferId, Instant now) {
        jdbc.update("""
            update deliverydispatch.delivery_offer set status = 'WITHDRAWN', responded_at = ?
            where delivery_task_id = ? and id <> ? and status = 'PENDING'
            """, Timestamp.from(now), deliveryTaskId, acceptedOfferId);
    }

    @Override
    public void withdrawAll(UUID deliveryTaskId, Instant now) {
        jdbc.update("""
            update deliverydispatch.delivery_offer set status = 'WITHDRAWN', responded_at = ?
            where delivery_task_id = ? and status = 'PENDING'
            """, Timestamp.from(now), deliveryTaskId);
    }
}
