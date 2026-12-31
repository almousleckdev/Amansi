package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingReminder;
import com.amansi.booking.domain.BookingReminderRepository;
import com.amansi.booking.domain.DaySummary;
import com.amansi.booking.domain.RemindedBooking;
import com.amansi.booking.domain.ReminderWindow;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.UUID;

@Repository
class JdbcBookingReminderRepository implements BookingReminderRepository {

    private static final int BATCH = 200;

    private final NamedParameterJdbcTemplate jdbc;

    JdbcBookingReminderRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public List<RemindedBooking> claim(BookingReminder reminder, ReminderWindow window, Instant now) {
        return jdbc.query(
            """
            with claimed as (
                insert into booking.booking_reminder (booking_id, reminder, starts_at, business_id, sent_at)
                select b.id, :reminder, b.starts_at, b.business_id, :now
                from booking.booking b
                where b.status = 'ACCEPTED' and b.attendance is null
                  and b.starts_at > :startsAfter and b.starts_at <= :startsUpTo
                  and coalesce(b.responded_at, b.created_at) <= b.starts_at - make_interval(secs => :acceptedAhead)
                  and (not :forCustomer or (b.customer_id is not null and not exists (
                      select 1 from booking.reminders_switched_off off where off.customer_id = b.customer_id)))
                  and not exists (
                      select 1 from booking.booking_reminder r
                      where r.booking_id = b.id and r.reminder = :reminder and r.starts_at = b.starts_at)
                order by b.starts_at
                limit :batch
                on conflict do nothing
                returning booking_id)
            select b.id, b.customer_id, b.business_id, b.business_display_name, b.location_name, b.starts_at, b.party_size
            from booking.booking b join claimed on claimed.booking_id = b.id
            order by b.starts_at
            """,
            new MapSqlParameterSource("reminder", reminder.name())
                .addValue("forCustomer", reminder.isForCustomer())
                .addValue("startsAfter", Timestamp.from(window.startsAfter()))
                .addValue("startsUpTo", Timestamp.from(window.startsUpTo()))
                .addValue("acceptedAhead", window.acceptedAhead().toSeconds())
                .addValue("now", Timestamp.from(now))
                .addValue("batch", BATCH),
            (rs, row) -> new RemindedBooking(
                rs.getObject("id", UUID.class), rs.getObject("customer_id", UUID.class),
                rs.getObject("business_id", UUID.class), rs.getString("business_display_name"),
                rs.getString("location_name"), rs.getTimestamp("starts_at").toInstant(), rs.getInt("party_size")));
    }

    @Override
    public List<DaySummary> claimSummaries(LocalDate day, ZoneId zone, Instant now) {
        return jdbc.query(
            """
            with expected as (
                select location_id, business_id, max(location_name) as location_name, count(*) as bookings,
                       sum(party_size) as guests, min(starts_at) as first_starts_at
                from booking.booking
                where status = 'ACCEPTED' and attendance is null and starts_at > :now and starts_at < :dayEnd
                group by location_id, business_id),
            claimed as (
                insert into booking.booking_day_summary (location_id, day, business_id, sent_at)
                select e.location_id, :day, e.business_id, :now from expected e
                where not exists (
                    select 1 from booking.booking_day_summary s where s.location_id = e.location_id and s.day = :day)
                limit :batch
                on conflict do nothing
                returning location_id)
            select e.business_id, e.location_name, e.bookings, e.guests, e.first_starts_at
            from expected e join claimed on claimed.location_id = e.location_id
            """,
            new MapSqlParameterSource("day", day)
                .addValue("dayEnd", Timestamp.from(day.plusDays(1).atStartOfDay(zone).toInstant()))
                .addValue("now", Timestamp.from(now))
                .addValue("batch", BATCH),
            (rs, row) -> new DaySummary(
                rs.getObject("business_id", UUID.class), rs.getString("location_name"), rs.getInt("bookings"),
                rs.getInt("guests"), rs.getTimestamp("first_starts_at").toInstant()));
    }
}
