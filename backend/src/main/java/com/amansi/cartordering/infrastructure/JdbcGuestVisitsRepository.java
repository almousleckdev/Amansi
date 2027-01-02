package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.GuestVisits;
import com.amansi.cartordering.domain.GuestVisitsRepository;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicLong;

@Repository
class JdbcGuestVisitsRepository implements GuestVisitsRepository {

    private static final String VISITS = """
        with visits as (
            select customer_id, kind, delivered_at as visited_at from cartordering.orders
            where kind = 'DELIVERY' and status = 'DELIVERED' and delivered_at >= :start
            union all
            select customer_id, 'TABLE', max(served_at) from cartordering.orders
            where kind = 'TABLE' and status = 'SERVED' and paid_at is not null and served_at >= :start
            group by customer_id, visit_id)
        select customer_id, count(*) filter (where kind = 'DELIVERY') as deliveries,
            count(*) filter (where kind = 'TABLE') as table_visits, max(visited_at) as last_visit_at,
            count(*) over () as total
        from visits v
        where not exists (select 1 from cartordering.forgotten_customer f where f.customer_id = v.customer_id)
        """;
    private static final RowMapper<GuestVisits> GUEST = (rs, row) -> new GuestVisits(
        rs.getObject("customer_id", UUID.class), rs.getInt("deliveries"), rs.getInt("table_visits"),
        rs.getTimestamp("last_visit_at").toInstant());

    private final NamedParameterJdbcTemplate jdbc;

    JdbcGuestVisitsRepository(JdbcTemplate jdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public Page<GuestVisits> since(Instant start, Instant recentStart, int fewestRecentVisits, PageRequest pageRequest) {
        var total = new AtomicLong();
        var guests = jdbc.query(
            VISITS + """
            group by customer_id
            having count(*) filter (where visited_at >= :recent) >= :fewest
            order by count(*) desc, max(visited_at) desc, customer_id
            limit :limit offset :offset
            """,
            new MapSqlParameterSource().addValue("start", Timestamp.from(start))
                .addValue("recent", Timestamp.from(recentStart)).addValue("fewest", fewestRecentVisits)
                .addValue("limit", pageRequest.size()).addValue("offset", pageRequest.offset()),
            (rs, row) -> {
                total.set(rs.getLong("total"));
                return GUEST.mapRow(rs, row);
            });
        return new Page<>(guests, pageRequest.page(), pageRequest.size(), total.get());
    }

    @Override
    public Optional<GuestVisits> of(UUID customerId, Instant start) {
        return jdbc.query(
                VISITS + " and customer_id = :customer group by customer_id",
                new MapSqlParameterSource().addValue("start", Timestamp.from(start)).addValue("customer", customerId), GUEST)
            .stream().findFirst();
    }

    @Override
    public Optional<String> favouriteDishOf(UUID customerId, Instant start) {
        return jdbc.queryForList(
                """
                select (array_agg(l.product_name order by coalesce(o.delivered_at, o.served_at) desc))[1]
                from cartordering.order_line l join cartordering.orders o on o.id = l.order_id
                where o.customer_id = :customer and o.paid_at is not null and o.status in ('DELIVERED', 'SERVED')
                    and coalesce(o.delivered_at, o.served_at) >= :start
                group by l.product_id
                order by sum(l.quantity) desc, max(coalesce(o.delivered_at, o.served_at)) desc
                limit 1
                """,
                new MapSqlParameterSource().addValue("start", Timestamp.from(start)).addValue("customer", customerId),
                String.class)
            .stream().findFirst();
    }
}
