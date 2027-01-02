package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.ChannelSales;
import com.amansi.cartordering.domain.CustomerFigures;
import com.amansi.cartordering.domain.DailyCustomers;
import com.amansi.cartordering.domain.DailyPoint;
import com.amansi.cartordering.domain.FrequencyBucket;
import com.amansi.cartordering.domain.HourlyCell;
import com.amansi.cartordering.domain.LocationSales;
import com.amansi.cartordering.domain.OrderKind;
import com.amansi.cartordering.domain.OrderReportRepository;
import com.amansi.cartordering.domain.ProductSales;
import com.amansi.cartordering.domain.SalesFigures;
import com.amansi.sharedkernel.ReportPeriod;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import java.sql.Date;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.EnumMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

abstract class JdbcOrderReports implements OrderReportRepository {

    static final String OPEN = "o.status not in ('CANCELLED', 'REJECTED')";
    static final String CLOSED = "o.status in ('CANCELLED', 'REJECTED')";
    static final String PAID_IN_APP = "o.payment_method = 'APP' and o.paid_at is not null";
    static final String PAID_IN_APP_OR_CASH = "o.paid_at is not null";
    private static final String UTC_DAY = "(o.paid_at at time zone 'UTC')::date";
    private static final String IN_PERIOD = " and o.paid_at >= :start and o.paid_at < :end";
    private static final List<String> FREQUENCY_LABELS = List.of("1", "2", "3-4", "5+");

    final NamedParameterJdbcTemplate jdbc;
    final String paidInPeriod;
    private final String firstOrders;

    JdbcOrderReports(JdbcTemplate jdbc, String paid) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbc);
        this.paidInPeriod = paid + IN_PERIOD;
        this.firstOrders = """
            select o.customer_id, min(o.paid_at) as first_at
            from cartordering.orders o
            where %s and %s
            group by o.customer_id
            """.formatted(paid, OPEN);
    }

    static MapSqlParameterSource window(Instant start, Instant endExclusive) {
        return new MapSqlParameterSource()
            .addValue("start", Timestamp.from(start))
            .addValue("end", Timestamp.from(endExclusive));
    }

    static MapSqlParameterSource window(ReportPeriod period) {
        return window(period.start(), period.endExclusive())
            .addValue("from", Date.valueOf(period.from()))
            .addValue("to", Date.valueOf(period.to()));
    }

    @Override
    public SalesFigures figures(Instant start, Instant endExclusive) {
        return jdbc.queryForObject("""
            select count(*) filter (where %1$s) as orders,
                   coalesce(sum(o.subtotal_minor_units) filter (where %1$s), 0) as food_sales,
                   coalesce(sum(o.total_minor_units) filter (where %1$s), 0) as total,
                   coalesce(sum(o.delivery_fee_minor_units) filter (where %1$s), 0) as delivery_fees,
                   coalesce(sum(o.commission_minor_units) filter (where %1$s), 0) as service_fees,
                   coalesce(sum(o.driver_fee_minor_units) filter (where %1$s), 0) as driver_fees,
                   count(*) filter (where %2$s) as refunded_orders,
                   coalesce(sum(o.subtotal_minor_units) filter (where %2$s), 0) as refunded_food_sales
            from cartordering.orders o
            where %3$s
            """.formatted(OPEN, CLOSED, paidInPeriod),
            window(start, endExclusive),
            (rs, rowNum) -> new SalesFigures(
                rs.getLong("orders"), rs.getLong("food_sales"), rs.getLong("total"), rs.getLong("delivery_fees"),
                rs.getLong("service_fees"), rs.getLong("driver_fees"), rs.getLong("refunded_orders"),
                rs.getLong("refunded_food_sales")));
    }

    @Override
    public Map<OrderKind, ChannelSales> byKind(ReportPeriod period) {
        var sales = new EnumMap<OrderKind, ChannelSales>(OrderKind.class);
        jdbc.query("""
            select o.kind, count(*) as orders, sum(o.subtotal_minor_units) as food_sales
            from cartordering.orders o
            where %s and %s
            group by o.kind
            """.formatted(paidInPeriod, OPEN),
            window(period),
            rs -> {
                sales.put(
                    OrderKind.valueOf(rs.getString("kind")), new ChannelSales(rs.getLong("orders"), rs.getLong("food_sales")));
            });
        return sales;
    }

    @Override
    public List<DailyPoint> daily(ReportPeriod period) {
        return jdbc.query("""
            select g.day::date as day,
                   coalesce(x.orders, 0) as orders, coalesce(x.food_sales, 0) as food_sales,
                   coalesce(x.total, 0) as total, coalesce(x.refunded, 0) as refunded,
                   coalesce(x.delivery_fees, 0) as delivery_fees, coalesce(x.service_fees, 0) as service_fees,
                   coalesce(x.driver_fees, 0) as driver_fees
            from generate_series(cast(:from as date), cast(:to as date), interval '1 day') as g(day)
            left join (
                select %4$s as day,
                       count(*) filter (where %1$s) as orders,
                       coalesce(sum(o.subtotal_minor_units) filter (where %1$s), 0) as food_sales,
                       coalesce(sum(o.total_minor_units) filter (where %1$s), 0) as total,
                       coalesce(sum(o.subtotal_minor_units) filter (where %2$s), 0) as refunded,
                       coalesce(sum(o.delivery_fee_minor_units) filter (where %1$s), 0) as delivery_fees,
                       coalesce(sum(o.commission_minor_units) filter (where %1$s), 0) as service_fees,
                       coalesce(sum(o.driver_fee_minor_units) filter (where %1$s), 0) as driver_fees
                from cartordering.orders o
                where %3$s
                group by 1
            ) x on x.day = g.day::date
            order by g.day
            """.formatted(OPEN, CLOSED, paidInPeriod, UTC_DAY),
            window(period),
            (rs, rowNum) -> new DailyPoint(
                rs.getDate("day").toLocalDate(), rs.getLong("orders"), rs.getLong("food_sales"), rs.getLong("total"),
                rs.getLong("refunded"), rs.getLong("delivery_fees"), rs.getLong("service_fees"),
                rs.getLong("driver_fees")));
    }

    @Override
    public List<ProductSales> topProducts(ReportPeriod period, int limit) {
        return jdbc.query("""
            select min(l.product_name) as name, sum(l.quantity) as quantity,
                   sum(l.line_total_minor_units) as food_sales
            from cartordering.order_line l
            join cartordering.orders o on o.id = l.order_id
            where %s and %s
            group by l.product_id
            order by food_sales desc, quantity desc
            limit :limit
            """.formatted(paidInPeriod, OPEN),
            window(period).addValue("limit", limit),
            (rs, rowNum) -> new ProductSales(rs.getString("name"), rs.getLong("quantity"), rs.getLong("food_sales")));
    }

    @Override
    public List<HourlyCell> hourly(ReportPeriod period) {
        return jdbc.query("""
            select extract(isodow from o.paid_at at time zone 'UTC')::int as weekday,
                   extract(hour from o.paid_at at time zone 'UTC')::int as hour,
                   count(*) as orders
            from cartordering.orders o
            where %s and %s
            group by 1, 2
            order by 1, 2
            """.formatted(paidInPeriod, OPEN),
            window(period),
            (rs, rowNum) -> new HourlyCell(rs.getInt("weekday"), rs.getInt("hour"), rs.getLong("orders")));
    }

    @Override
    public List<LocationSales> locations(ReportPeriod period) {
        return jdbc.query("""
            select o.location_id, min(o.location_name) as name, count(*) as orders,
                   sum(o.subtotal_minor_units) as food_sales
            from cartordering.orders o
            where %s and %s
            group by o.location_id
            order by food_sales desc
            """.formatted(paidInPeriod, OPEN),
            window(period),
            (rs, rowNum) -> new LocationSales(
                (UUID) rs.getObject("location_id"), rs.getString("name"), rs.getLong("orders"),
                rs.getLong("food_sales")));
    }

    @Override
    public CustomerFigures customers(ReportPeriod period) {
        return jdbc.queryForObject("""
            with first_orders as (%s),
            active as (
                select distinct o.customer_id from cartordering.orders o where %s and %s
            )
            select count(*) as unique_customers, count(*) filter (where f.first_at >= :start) as new_customers
            from active a join first_orders f on f.customer_id = a.customer_id
            """.formatted(firstOrders, paidInPeriod, OPEN),
            window(period),
            (rs, rowNum) -> new CustomerFigures(rs.getLong("unique_customers"), rs.getLong("new_customers")));
    }

    @Override
    public List<DailyCustomers> dailyCustomers(ReportPeriod period) {
        return jdbc.query("""
            with first_orders as (%s),
            day_orders as (
                select distinct %s as day, o.customer_id
                from cartordering.orders o
                where %s and %s
            )
            select g.day::date as day,
                   count(d.customer_id) filter (where (f.first_at at time zone 'UTC')::date = g.day::date) as new_customers,
                   count(d.customer_id) filter (where (f.first_at at time zone 'UTC')::date < g.day::date) as returning_customers
            from generate_series(cast(:from as date), cast(:to as date), interval '1 day') as g(day)
            left join day_orders d on d.day = g.day::date
            left join first_orders f on f.customer_id = d.customer_id
            group by g.day
            order by g.day
            """.formatted(firstOrders, UTC_DAY, paidInPeriod, OPEN),
            window(period),
            (rs, rowNum) -> new DailyCustomers(
                rs.getDate("day").toLocalDate(), rs.getLong("new_customers"), rs.getLong("returning_customers")));
    }

    @Override
    public List<FrequencyBucket> frequency(ReportPeriod period) {
        var counts = new LinkedHashMap<String, Long>();
        FREQUENCY_LABELS.forEach(label -> counts.put(label, 0L));
        jdbc.query("""
            select case when c.orders = 1 then '1' when c.orders = 2 then '2' when c.orders <= 4 then '3-4'
                        else '5+' end as bucket,
                   count(*) as customers
            from (
                select o.customer_id, count(*) as orders
                from cartordering.orders o
                where %s and %s
                group by o.customer_id
            ) c
            group by 1
            """.formatted(paidInPeriod, OPEN),
            window(period),
            rs -> {
                counts.put(rs.getString("bucket"), rs.getLong("customers"));
            });
        return counts.entrySet().stream().map(entry -> new FrequencyBucket(entry.getKey(), entry.getValue())).toList();
    }
}
