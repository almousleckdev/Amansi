package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.OrderReports.BalancePage;
import com.amansi.cartordering.domain.OrderReports.BusinessBalance;
import com.amansi.cartordering.domain.OrderReports.BusinessSales;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.PlatformOrderReports;
import com.amansi.sharedkernel.ReportPeriod;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.stereotype.Repository;

import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Repository
class PlatformOrderReportsImpl extends JdbcOrderReports implements PlatformOrderReports {

    PlatformOrderReportsImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        super(adminJdbc);
    }

    @Override
    public List<BusinessSales> businesses(ReportPeriod period, int limit) {
        return jdbc.query("""
            select o.business_id, min(o.business_display_name) as name, count(*) as orders,
                   sum(o.subtotal_minor_units) as food_sales, sum(o.commission_minor_units) as service_fees,
                   sum(o.driver_fee_minor_units) as driver_fees, sum(o.total_minor_units) as total
            from cartordering.orders o
            where %s and %s
            group by o.business_id
            order by food_sales desc
            limit :limit
            """.formatted(PAID_IN_PERIOD, OPEN),
            window(period).addValue("limit", limit),
            (rs, rowNum) -> new BusinessSales(
                (UUID) rs.getObject("business_id"), rs.getString("name"), rs.getLong("orders"),
                rs.getLong("food_sales"), rs.getLong("service_fees"), rs.getLong("driver_fees"),
                rs.getLong("total")));
    }

    @Override
    public long activeBusinesses(ReportPeriod period) {
        var count = jdbc.queryForObject(
            "select count(distinct o.business_id) from cartordering.orders o where %s and %s"
                .formatted(PAID_IN_PERIOD, OPEN),
            window(period), Long.class);
        return count == null ? 0 : count;
    }

    @Override
    public Map<OrderStatus, Long> pipeline() {
        var counts = new EnumMap<OrderStatus, Long>(OrderStatus.class);
        jdbc.query("""
            select o.status, count(*) as total
            from cartordering.orders o
            where o.status in ('PENDING_PAYMENT', 'PLACED', 'ACCEPTED', 'PREPARING', 'READY_FOR_PICKUP')
            group by o.status
            """,
            new MapSqlParameterSource(),
            rs -> {
                counts.put(OrderStatus.valueOf(rs.getString("status")), rs.getLong("total"));
            });
        return counts;
    }

    @Override
    public BalancePage balances(PageRequest pageRequest) {
        var parameters = new MapSqlParameterSource()
            .addValue("limit", pageRequest.size()).addValue("offset", pageRequest.offset());
        var items = jdbc.query("""
            select o.business_id, min(o.business_display_name) as name,
                   count(*) filter (where %1$s) as orders,
                   coalesce(sum(o.subtotal_minor_units), 0) as gross,
                   coalesce(sum(o.subtotal_minor_units) filter (where %2$s), 0) as refunded,
                   max(o.paid_at) as last_sale_at
            from cartordering.orders o
            where o.paid_at is not null
            group by o.business_id
            order by (coalesce(sum(o.subtotal_minor_units), 0)
                      - coalesce(sum(o.subtotal_minor_units) filter (where %2$s), 0)) desc, name
            limit :limit offset :offset
            """.formatted(OPEN, CLOSED),
            parameters,
            (rs, rowNum) -> new BusinessBalance(
                (UUID) rs.getObject("business_id"), rs.getString("name"), rs.getLong("orders"), rs.getLong("gross"),
                rs.getLong("refunded"), rs.getTimestamp("last_sale_at").toInstant()));
        var total = jdbc.queryForObject(
            "select count(distinct o.business_id) from cartordering.orders o where o.paid_at is not null",
            new MapSqlParameterSource(), Long.class);
        var awaiting = jdbc.queryForObject("""
            select coalesce(sum(o.subtotal_minor_units) filter (where %s), 0)
            from cartordering.orders o
            where o.paid_at is not null
            """.formatted(OPEN),
            new MapSqlParameterSource(), Long.class);
        return new BalancePage(
            items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total, awaiting == null ? 0 : awaiting);
    }
}
