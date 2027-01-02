package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingOutcomes;
import com.amansi.booking.domain.BookingReportReader;
import com.amansi.booking.domain.PeakOfDay;
import com.amansi.sharedkernel.ReportPeriod;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;

@Repository
class JdbcBookingReportReader implements BookingReportReader {

    private static final String IN_PERIOD = " starts_at >= ? and starts_at < ? ";

    private final JdbcTemplate jdbc;

    JdbcBookingReportReader(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public BookingOutcomes outcomes(ReportPeriod period) {
        return Objects.requireNonNull(jdbc.queryForObject(
            """
            select coalesce(sum(party_size) filter (where attendance = 'ARRIVED'), 0) as people,
                count(*) filter (where attendance = 'ARRIVED') as arrived,
                count(*) filter (where status = 'CANCELLED') as cancelled,
                count(*) filter (where attendance = 'NO_SHOW') as missed
            from booking.booking where
            """ + IN_PERIOD,
            (rs, row) -> new BookingOutcomes(
                rs.getLong("people"), rs.getLong("arrived"), rs.getLong("cancelled"), rs.getLong("missed")),
            startOf(period), endOf(period)));
    }

    @Override
    public Map<DayOfWeek, Long> peopleByWeekday(ReportPeriod period) {
        var people = new EnumMap<DayOfWeek, Long>(DayOfWeek.class);
        for (var day : DayOfWeek.values()) {
            people.put(day, 0L);
        }
        jdbc.query(
            "select extract(isodow from starts_at at time zone 'UTC')::int as weekday, sum(party_size) as people"
                + " from booking.booking where attendance = 'ARRIVED' and" + IN_PERIOD + "group by 1",
            rs -> {
                people.put(DayOfWeek.of(rs.getInt("weekday")), rs.getLong("people"));
            },
            startOf(period), endOf(period));
        return people;
    }

    @Override
    public List<PeakOfDay> peaks(ReportPeriod period) {
        return jdbc.query(
            """
            with arrived as (
                select location_id, starts_at, starts_at + make_interval(mins => duration_minutes) as ends_at, party_size
                from booking.booking where attendance = 'ARRIVED' and
            """ + IN_PERIOD + """
            ), moments as (
                select m.location_id, m.starts_at, sum(a.party_size) as people
                from (select distinct location_id, starts_at from arrived) m
                join arrived a on a.location_id = m.location_id and a.starts_at <= m.starts_at and a.ends_at > m.starts_at
                group by m.location_id, m.starts_at)
            select location_id, (starts_at at time zone 'UTC')::date as day, max(people) as people
            from moments group by 1, 2
            """,
            (rs, row) -> new PeakOfDay(
                rs.getObject("location_id", UUID.class), rs.getObject("day", LocalDate.class), rs.getInt("people")),
            startOf(period), endOf(period));
    }

    private static Timestamp startOf(ReportPeriod period) {
        return Timestamp.from(period.start());
    }

    private static Timestamp endOf(ReportPeriod period) {
        return Timestamp.from(period.endExclusive());
    }
}
