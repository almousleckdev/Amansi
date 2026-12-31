package com.amansi.vendormanagement.infrastructure;

import com.amansi.vendormanagement.domain.BookingSettings;
import com.amansi.vendormanagement.domain.BookingSettingsRepository;
import com.amansi.vendormanagement.domain.Location;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.Duration;
import java.time.LocalDate;
import java.util.HashSet;
import java.util.UUID;

@Repository
class BookingSettingsRepositoryImpl implements BookingSettingsRepository {

    private final JdbcTemplate jdbc;

    BookingSettingsRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public BookingSettings findByLocation(UUID locationId) {
        var closedDays = new HashSet<>(jdbc.queryForList(
            "select closed_on from vendormanagement.booking_closed_day where location_id = ?", LocalDate.class, locationId));
        return jdbc.query(
                """
                select accepts_bookings, visit_minutes, min_notice_hours, largest_party
                from vendormanagement.booking_settings
                where location_id = ?
                """,
                (rs, row) -> new BookingSettings(
                    rs.getBoolean("accepts_bookings"), Duration.ofMinutes(rs.getInt("visit_minutes")), Duration.ofHours(rs.getInt("min_notice_hours")),
                    rs.getInt("largest_party"), closedDays),
                locationId)
            .stream().findFirst().orElseGet(BookingSettings::usual);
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
