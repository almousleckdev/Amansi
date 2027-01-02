package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.AddedGuest;
import com.amansi.booking.domain.Attendance;
import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingExtra;
import com.amansi.booking.domain.BookingItem;
import com.amansi.booking.domain.BookingRepository;
import com.amansi.booking.domain.BookingStatus;
import com.amansi.booking.domain.BookingTableRepository;
import com.amansi.booking.domain.ChosenOption;
import com.amansi.booking.domain.Occasion;
import com.amansi.booking.domain.VendorBookingView;
import com.amansi.booking.domain.VisitOutcome;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collection;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Repository
class BookingRepositoryImpl implements BookingRepository {

    private static final String SELECT = """
        select id, customer_id, guest_name, added_by, request_id, business_id, location_id, business_display_name, location_name, starts_at,
               duration_minutes, party_size,
               occasion, note, contact_phone, status, reason, responded_at, hidden_by_customer, unanswered,
               attendance, attendance_marked_at, attendance_marked_by, left_at, confirmed_at, created_at, updated_at,
               (select party.id from booking.party_request party where party.booking_id = booking.id) as party_id
        from booking.booking
        """;

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;
    private final BookingTableRepository tables;
    private final ChosenExtraRows extras;

    BookingRepositoryImpl(JdbcTemplate jdbc, BookingTableRepository tables) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
        this.tables = tables;
        this.extras = ChosenExtraRows.ofBookings(jdbc);
    }

    @Override
    public void insert(Booking booking, Instant slotStart) {
        var guest = booking.guest();
        jdbc.update(
            """
            insert into booking.booking
                (id, customer_id, business_id, location_id, business_display_name, location_name, starts_at,
                 slot_start, duration_minutes, party_size, occasion, note, contact_phone, status, reason, responded_at,
                 created_at, updated_at, requested_at, guest_name, added_by, request_id)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            booking.id(), booking.customerId(), booking.businessId(), booking.locationId(),
            booking.businessDisplayName(), booking.locationName(), Timestamp.from(booking.startsAt()),
            Timestamp.from(slotStart), booking.visit().toMinutes(), booking.partySize(), booking.occasion().name(), booking.note(),
            booking.contactPhone().value(), booking.status().name(), booking.reason(), timestampOf(booking.respondedAt()),
            Timestamp.from(booking.createdAt()), Timestamp.from(booking.updatedAt()), Timestamp.from(booking.createdAt()),
            guest == null ? null : guest.name(), guest == null ? null : guest.addedBy(), guest == null ? null : guest.requestId());
        insertChoices(booking);
    }

    private void insertChoices(Booking booking) {
        var position = 0;
        for (var item : booking.items()) {
            insertItem(booking, item, position++);
        }
        extras.replace(booking.id(), booking.businessId(), booking.extras());
    }

    private void insertItem(Booking booking, BookingItem item, int position) {
        var itemId = UUID.randomUUID();
        jdbc.update(
            """
            insert into booking.booking_item
                (id, booking_id, business_id, product_id, product_name, unit_price_minor_units, currency, quantity,
                 position, image_url)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            itemId, booking.id(), booking.businessId(), item.productId(), item.productName(),
            item.unitPrice().amountMinorUnits(), item.unitPrice().currency().name(), item.quantity(), position, item.imageUrl());
        for (var option : item.options()) {
            jdbc.update(
                """
                insert into booking.booking_item_option
                    (id, booking_item_id, business_id, option_id, option_name, price_delta_minor_units)
                values (?, ?, ?, ?, ?, ?)
                """,
                UUID.randomUUID(), itemId, booking.businessId(), option.optionId(), option.name(),
                option.priceDelta().amountMinorUnits());
        }
    }

    @Override
    public Optional<Booking> findById(UUID id) {
        var rows = jdbc.query(SELECT + " where id = ?", BookingRepositoryImpl::mapRow, id);
        return withItems(rows).stream().findFirst();
    }

    @Override
    public Optional<Booking> findByRequestId(UUID requestId) {
        var rows = jdbc.query(SELECT + " where request_id = ?", BookingRepositoryImpl::mapRow, requestId);
        return withItems(rows).stream().findFirst();
    }

    @Override
    public boolean update(Booking booking, BookingStatus previousStatus) {
        var changed = jdbc.update(
            """
            update booking.booking
            set status = ?, reason = ?, responded_at = ?, hidden_by_customer = ?, confirmed_at = ?, updated_at = ?
            where id = ? and status = ?
            """,
            booking.status().name(), booking.reason(), timestampOf(booking.respondedAt()),
            booking.hiddenByCustomer(), timestampOf(booking.confirmedAt()), Timestamp.from(booking.updatedAt()), booking.id(), previousStatus.name()) == 1;
        if (changed && booking.status() != BookingStatus.ACCEPTED) {
            tables.free(booking.id());
        }
        return changed;
    }

    @Override
    public boolean revise(Booking booking, BookingStatus previousStatus, Instant slotStart) {
        var changed = jdbc.update(
            """
            update booking.booking
            set starts_at = ?, slot_start = ?, duration_minutes = ?, party_size = ?, occasion = ?, note = ?,
                contact_phone = ?, status = ?, reason = ?, responded_at = ?, confirmed_at = null, updated_at = ?,
                requested_at = ?, restaurant_reminded_at = null
            where id = ? and status = ? and attendance is null
            """,
            Timestamp.from(booking.startsAt()), Timestamp.from(slotStart), booking.visit().toMinutes(),
            booking.partySize(), booking.occasion().name(), booking.note(), booking.contactPhone().value(), booking.status().name(),
            booking.reason(), timestampOf(booking.respondedAt()), Timestamp.from(booking.updatedAt()),
            Timestamp.from(booking.updatedAt()), booking.id(), previousStatus.name()) == 1;
        if (!changed) {
            return false;
        }
        tables.forget(booking.id());
        jdbc.update(
            "delete from booking.booking_item_option where booking_item_id in "
                + "(select id from booking.booking_item where booking_id = ?)", booking.id());
        jdbc.update("delete from booking.booking_item where booking_id = ?", booking.id());
        insertChoices(booking);
        return true;
    }

    @Override
    public boolean saveOutcome(Booking booking) {
        var outcome = booking.outcome();
        return jdbc.update(
            """
            update booking.booking
            set attendance = ?, attendance_marked_at = ?, attendance_marked_by = ?, left_at = ?, updated_at = ?
            where id = ? and status = 'ACCEPTED'
            """,
            outcome == null ? null : outcome.attendance().name(),
            outcome == null ? null : Timestamp.from(outcome.markedAt()),
            outcome == null ? null : outcome.markedBy(),
            outcome == null ? null : timestampOf(outcome.leftAt()),
            Timestamp.from(booking.updatedAt()), booking.id()) == 1;
    }

    @Override
    public Page<Booking> listForCustomer(@Nullable UUID locationId, PageRequest pageRequest) {
        var params = new MapSqlParameterSource()
            .addValue("locationId", locationId)
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        var filter = locationId == null
            ? " where not hidden_by_customer"
            : " where not hidden_by_customer and location_id = :locationId";
        var rows = named.query(
            SELECT + filter + " order by starts_at desc, id limit :limit offset :offset", params,
            BookingRepositoryImpl::mapRow);
        var total = named.queryForObject("select count(*) from booking.booking" + filter, params, Long.class);
        return new Page<>(withItems(rows), pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public Page<Booking> listForBusiness(VendorBookingView view, Instant now, PageRequest pageRequest) {
        var params = new MapSqlParameterSource()
            .addValue("now", Timestamp.from(now))
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        var where = " where " + predicateOf(view);
        var order = view == VendorBookingView.HISTORY ? "starts_at desc, id" : "starts_at, id";
        var rows = named.query(
            SELECT + where + " order by " + order + " limit :limit offset :offset", params, BookingRepositoryImpl::mapRow);
        var total = named.queryForObject("select count(*) from booking.booking" + where, params, Long.class);
        return new Page<>(withItems(rows), pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public Map<VendorBookingView, Long> countsForBusiness(Instant now) {
        var counts = new EnumMap<VendorBookingView, Long>(VendorBookingView.class);
        for (var view : VendorBookingView.values()) {
            var total = named.queryForObject(
                "select count(*) from booking.booking where " + predicateOf(view),
                new MapSqlParameterSource("now", Timestamp.from(now)), Long.class);
            counts.put(view, total == null ? 0 : total);
        }
        return counts;
    }

    @Override
    public void lockLocation(UUID locationId) {
        jdbc.queryForObject(
            "select pg_advisory_xact_lock(hashtextextended(?, 0))::text", String.class,
            "booking@" + locationId);
    }

    private static String predicateOf(VendorBookingView view) {
        return switch (view) {
            case REQUESTS -> "status = 'PENDING' and starts_at >= :now";
            case UPCOMING -> "status = 'ACCEPTED' and starts_at >= :now";
            case HISTORY -> "not (status in ('PENDING', 'ACCEPTED') and starts_at >= :now)";
        };
    }

    @Override
    public List<Booking> findAll(List<UUID> ids) {
        if (ids.isEmpty()) {
            return List.of();
        }
        return withItems(named.query(
            SELECT + " where id in (:ids) order by starts_at, id", Map.of("ids", ids), BookingRepositoryImpl::mapRow));
    }

    @Override
    public List<Booking> acceptedAt(UUID locationId, Instant from, Instant to) {
        return withItems(named.query(
            SELECT + """
                 where location_id = :locationId and status = 'ACCEPTED' and starts_at between :from and :to
                order by starts_at, id
                """,
            new MapSqlParameterSource("locationId", locationId).addValue("from", Timestamp.from(from))
                .addValue("to", Timestamp.from(to)), BookingRepositoryImpl::mapRow));
    }

    private List<Booking> withItems(List<BookingRow> rows) {
        if (rows.isEmpty()) {
            return List.of();
        }
        var ids = rows.stream().map(BookingRow::id).toList();
        var items = itemsOf(ids);
        var chosen = extras.of(ids);
        return rows.stream()
            .map(row -> toBooking(row, items.getOrDefault(row.id(), List.of()), chosen.getOrDefault(row.id(), List.of())))
            .toList();
    }

    private Map<UUID, List<BookingItem>> itemsOf(Collection<UUID> bookingIds) {
        var optionsByItem = new HashMap<UUID, List<ChosenOption>>();
        named.query(
            """
            select o.booking_item_id, o.option_id, o.option_name, o.price_delta_minor_units, i.currency
            from booking.booking_item_option o
            join booking.booking_item i on i.id = o.booking_item_id
            where i.booking_id in (:ids)
            order by o.option_name
            """,
            new MapSqlParameterSource("ids", bookingIds),
            rs -> {
                optionsByItem
                    .computeIfAbsent((UUID) rs.getObject("booking_item_id"), id -> new ArrayList<>())
                    .add(new ChosenOption(
                        (UUID) rs.getObject("option_id"), rs.getString("option_name"),
                        Money.of(rs.getLong("price_delta_minor_units"), CurrencyCode.valueOf(rs.getString("currency")))));
            });
        var itemsByBooking = new HashMap<UUID, List<BookingItem>>();
        named.query(
            """
            select id, booking_id, product_id, product_name, unit_price_minor_units, currency, quantity, image_url
            from booking.booking_item
            where booking_id in (:ids)
            order by position
            """,
            new MapSqlParameterSource("ids", bookingIds),
            rs -> {
                var itemId = (UUID) rs.getObject("id");
                itemsByBooking
                    .computeIfAbsent((UUID) rs.getObject("booking_id"), id -> new ArrayList<>())
                    .add(new BookingItem(
                        (UUID) rs.getObject("product_id"), rs.getString("product_name"),
                        Money.of(rs.getLong("unit_price_minor_units"), CurrencyCode.valueOf(rs.getString("currency"))),
                        rs.getInt("quantity"), optionsByItem.getOrDefault(itemId, List.of()), rs.getString("image_url")));
            });
        return itemsByBooking;
    }

    private static BookingRow mapRow(ResultSet rs, int rowNum) throws SQLException {
        var responded = rs.getTimestamp("responded_at");
        var confirmed = rs.getTimestamp("confirmed_at");
        return new BookingRow(
            (UUID) rs.getObject("id"), (UUID) rs.getObject("customer_id"), guestOf(rs), (UUID) rs.getObject("business_id"),
            (UUID) rs.getObject("location_id"), rs.getString("business_display_name"), rs.getString("location_name"),
            rs.getTimestamp("starts_at").toInstant(), Duration.ofMinutes(rs.getInt("duration_minutes")), rs.getInt("party_size"),
            Occasion.valueOf(rs.getString("occasion")), rs.getString("note"),
            PhoneNumber.of(rs.getString("contact_phone")), BookingStatus.valueOf(rs.getString("status")),
            rs.getString("reason"), responded == null ? null : responded.toInstant(), rs.getBoolean("hidden_by_customer"),
            rs.getBoolean("unanswered"), outcomeOf(rs), confirmed == null ? null : confirmed.toInstant(),
            rs.getObject("party_id", UUID.class),
            rs.getTimestamp("created_at").toInstant(), rs.getTimestamp("updated_at").toInstant());
    }

    private static @Nullable AddedGuest guestOf(ResultSet rs) throws SQLException {
        var addedBy = rs.getObject("added_by", UUID.class);
        return addedBy == null
            ? null
            : new AddedGuest(rs.getString("guest_name"), addedBy, rs.getObject("request_id", UUID.class));
    }

    private static @Nullable VisitOutcome outcomeOf(ResultSet rs) throws SQLException {
        var attendance = rs.getString("attendance");
        if (attendance == null) {
            return null;
        }
        var left = rs.getTimestamp("left_at");
        return new VisitOutcome(
            Attendance.valueOf(attendance), rs.getTimestamp("attendance_marked_at").toInstant(),
            rs.getObject("attendance_marked_by", UUID.class), left == null ? null : left.toInstant());
    }

    private static Booking toBooking(BookingRow row, List<BookingItem> items, List<BookingExtra> extras) {
        return Booking.reconstitute(
            row.id(), row.customerId(), row.guest(), row.businessId(), row.locationId(), row.locationName(),
            row.businessDisplayName(), row.startsAt(), row.visit(), row.partySize(), row.occasion(), row.note(), row.contactPhone(),
            items, extras, row.partyId(), row.status(), row.reason(), row.respondedAt(), row.hiddenByCustomer(), row.unanswered(), row.outcome(), row.confirmedAt(),
            row.createdAt(), row.updatedAt());
    }

    private static @Nullable Timestamp timestampOf(@Nullable Instant instant) {
        return instant == null ? null : Timestamp.from(instant);
    }
}
