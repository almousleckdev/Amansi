package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.DriverWithdrawal;
import com.amansi.paymentscommission.domain.DriverWithdrawalRepository;
import com.amansi.paymentscommission.domain.WithdrawalStatus;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Repository
class JdbcDriverWithdrawalRepository implements DriverWithdrawalRepository {

    private static final String SELECT = "select " + WithdrawalRows.COLUMNS + " from paymentscommission.driver_withdrawal ";

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    JdbcDriverWithdrawalRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public void insert(DriverWithdrawal withdrawal, @Nullable UUID requestId) {
        jdbc.update("""
            insert into paymentscommission.driver_withdrawal
                (id, driver_id, amount_minor_units, currency, status, provider, account_reference, requested_at,
                 request_id)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            withdrawal.id(), withdrawal.driverId(), withdrawal.amount().amountMinorUnits(),
            withdrawal.amount().currency().name(), withdrawal.status().name(), withdrawal.provider().name(),
            withdrawal.accountReference(), Timestamp.from(withdrawal.requestedAt()), requestId);
    }

    @Override
    public Optional<DriverWithdrawal> findByRequestId(UUID driverId, UUID requestId) {
        return jdbc.query(SELECT + "where driver_id = ? and request_id = ?", WithdrawalRows.MAPPER, driverId, requestId)
            .stream().findFirst();
    }

    @Override
    public Optional<DriverWithdrawal> findByIdForUpdate(UUID id) {
        return jdbc.query(SELECT + "where id = ? for update", WithdrawalRows.MAPPER, id).stream().findFirst();
    }

    @Override
    public void save(DriverWithdrawal withdrawal) {
        jdbc.update("""
            update paymentscommission.driver_withdrawal
            set status = ?, resolved_at = ?, resolved_by = ?, reject_reason = ?
            where id = ?
            """,
            withdrawal.status().name(),
            withdrawal.resolvedAt() == null ? null : Timestamp.from(withdrawal.resolvedAt()),
            withdrawal.resolvedBy(), withdrawal.rejectReason(), withdrawal.id());
    }

    @Override
    public Page<DriverWithdrawal> findByStatuses(Set<WithdrawalStatus> statuses, PageRequest pageRequest) {
        var parameters = new MapSqlParameterSource("statuses", statuses.stream().map(WithdrawalStatus::name).toList())
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        var total = named.queryForObject(
            "select count(*) from paymentscommission.driver_withdrawal where status in (:statuses)",
            parameters, Long.class);
        var items = named.query(
            SELECT + "where status in (:statuses) order by requested_at limit :limit offset :offset",
            parameters, WithdrawalRows.MAPPER);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public Page<DriverWithdrawal> findByDriver(UUID driverId, PageRequest pageRequest) {
        var total = jdbc.queryForObject(
            "select count(*) from paymentscommission.driver_withdrawal where driver_id = ?", Long.class, driverId);
        var items = jdbc.query(
            SELECT + "where driver_id = ? order by requested_at desc limit ? offset ?",
            WithdrawalRows.MAPPER, driverId, pageRequest.size(), pageRequest.offset());
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }
}
