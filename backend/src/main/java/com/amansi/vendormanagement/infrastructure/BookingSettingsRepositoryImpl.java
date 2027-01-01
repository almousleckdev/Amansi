package com.amansi.vendormanagement.infrastructure;

import com.amansi.vendormanagement.domain.BookingSettings;
import com.amansi.vendormanagement.domain.BookingSettingsRepository;
import com.amansi.vendormanagement.domain.Location;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.Duration;
import java.time.LocalDate;
import java.util.Collection;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Repository
class BookingSettingsRepositoryImpl implements BookingSettingsRepository {

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    BookingSettingsRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public BookingSettings findByLocation(UUID locationId) {
        return findByLocations(List.of(locationId)).get(locationId);
    }

    @Override
    public Map<UUID, BookingSettings> findByLocations(Collection<UUID> locationIds) {
        if (locationIds.isEmpty()) {
            return Map.of();
        }
        var ids = Map.of("ids", locationIds);
        var closedDays = new HashMap<UUID, Set<LocalDate>>();
        named.query(
            "select location_id, closed_on from vendormanagement.booking_closed_day where location_id in (:ids)", ids,
            (RowCallbackHandler) rs -> closedDays
                .computeIfAbsent(rs.getObject("location_id", UUID.class), id -> new HashSet<>())
                .add(rs.getObject("closed_on", LocalDate.class)));
        var settings = new HashMap<UUID, BookingSettings>();
        locationIds.forEach(id -> settings.put(id, BookingSettings.usual()));
        named.query(
            """
            select location_id, accepts_bookings, visit_minutes, min_notice_hours, largest_party
            from vendormanagement.booking_settings
            where location_id in (:ids)
            """,
            ids,
            (RowCallbackHandler) rs -> {
                var id = rs.getObject("location_id", UUID.class);
                settings.put(id, new BookingSettings(
                    rs.getBoolean("accepts_bookings"), Duration.ofMinutes(rs.getInt("visit_minutes")),
                    Duration.ofHours(rs.getInt("min_notice_hours")), rs.getInt("largest_party"),
                    closedDays.getOrDefault(id, Set.of())));
            });
        return settings;
    }

    @Override
    public void save(Location location, BookingSettings settings) {
        var businessId = location.businessId().value();
        jdbc.update(
            """
            insert into vendormanagement.booking_settings
                (location_id, business_id, accepts_bookings, visit_minutes, min_notice_hours, largest_party)
            values (?, ?, ?, ?, ?, ?)
            on conflict (location_id) do update
            set accepts_bookings = excluded.accepts_bookings, visit_minutes = excluded.visit_minutes,
                min_notice_hours = excluded.min_notice_hours,
                largest_party = excluded.largest_party
            """,
            location.id(), businessId, settings.acceptsBookings(), settings.visit().toMinutes(), settings.minNotice().toHours(),
            settings.largestParty());
        jdbc.update("delete from vendormanagement.booking_closed_day where location_id = ?", location.id());
        jdbc.batchUpdate(
            "insert into vendormanagement.booking_closed_day (location_id, business_id, closed_on) values (?, ?, ?)",
            settings.closedDays().stream().map(day -> new Object[] {location.id(), businessId, day}).toList());
    }
}
