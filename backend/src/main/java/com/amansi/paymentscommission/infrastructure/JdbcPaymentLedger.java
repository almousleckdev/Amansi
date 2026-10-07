package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.PaymentLedger;
import com.amansi.paymentscommission.domain.PaymentLedgerEntry;
import com.amansi.paymentscommission.domain.PaymentLedgerTotals;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.ReportPeriod;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import java.sql.Timestamp;
import java.util.Set;
import java.util.UUID;

abstract class JdbcPaymentLedger implements PaymentLedger {

    private static final String MOMENT = "coalesce(p.captured_at, p.created_at)";

    private final NamedParameterJdbcTemplate jdbc;

    JdbcPaymentLedger(JdbcTemplate jdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbc);
    }

    private static MapSqlParameterSource window(ReportPeriod period) {
        return new MapSqlParameterSource()
            .addValue("start", Timestamp.from(period.start()))
            .addValue("end", Timestamp.from(period.endExclusive()));
    }

    @Override
    public Page<PaymentLedgerEntry> page(Set<PaymentStatus> statuses, ReportPeriod period, PageRequest pageRequest) {
        if (statuses.isEmpty()) {
            return new Page<>(java.util.List.of(), pageRequest.page(), pageRequest.size(), 0);
        }
        var parameters = window(period)
            .addValue("statuses", statuses.stream().map(Enum::name).toList())
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        var items = jdbc.query("""
            select p.id, p.order_id, p.status, p.amount_minor_units, p.currency, p.provider, p.provider_reference,
                   p.created_at, p.captured_at, p.refunded_at
            from paymentscommission.payment p
            where p.status in (:statuses) and %s >= :start and %s < :end
            order by %s desc, p.id
            limit :limit offset :offset
            """.formatted(MOMENT, MOMENT, MOMENT),
            parameters,
            (rs, rowNum) -> new PaymentLedgerEntry(
                (UUID) rs.getObject("id"), (UUID) rs.getObject("order_id"),
                PaymentStatus.valueOf(rs.getString("status")), rs.getLong("amount_minor_units"),
                rs.getString("currency"), rs.getString("provider"), rs.getString("provider_reference"),
                rs.getTimestamp("created_at").toInstant(),
                rs.getTimestamp("captured_at") == null ? null : rs.getTimestamp("captured_at").toInstant(),
                rs.getTimestamp("refunded_at") == null ? null : rs.getTimestamp("refunded_at").toInstant()));
        var total = jdbc.queryForObject(
            "select count(*) from paymentscommission.payment p where p.status in (:statuses) and %s >= :start and %s < :end"
                .formatted(MOMENT, MOMENT),
            parameters, Long.class);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public PaymentLedgerTotals totals(ReportPeriod period) {
        return jdbc.queryForObject("""
            select count(*) filter (where p.captured_at >= :start and p.captured_at < :end) as collected_count,
                   coalesce(sum(p.amount_minor_units) filter (where p.captured_at >= :start and p.captured_at < :end), 0) as collected_amount,
                   count(*) filter (where p.status = 'REFUNDED' and p.refunded_at >= :start and p.refunded_at < :end) as refunded_count,
                   coalesce(sum(p.amount_minor_units) filter (where p.status = 'REFUNDED' and p.refunded_at >= :start and p.refunded_at < :end), 0) as refunded_amount,
                   count(*) filter (where p.status = 'REFUND_PENDING') as refunds_pending,
                   count(*) filter (where p.status = 'REFUND_FAILED') as refunds_failed
            from paymentscommission.payment p
            """,
            window(period),
            (rs, rowNum) -> new PaymentLedgerTotals(
                rs.getLong("collected_count"), rs.getLong("collected_amount"), rs.getLong("refunded_count"),
                rs.getLong("refunded_amount"), rs.getLong("refunds_pending"), rs.getLong("refunds_failed")));
    }
}
