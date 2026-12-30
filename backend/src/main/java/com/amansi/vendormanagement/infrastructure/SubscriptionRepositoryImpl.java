package com.amansi.vendormanagement.infrastructure;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.BusinessSubscription;
import com.amansi.vendormanagement.domain.SubscriptionFilter;
import com.amansi.vendormanagement.domain.SubscriptionOverview;
import com.amansi.vendormanagement.domain.SubscriptionPayment;
import com.amansi.vendormanagement.domain.SubscriptionPolicy;
import com.amansi.vendormanagement.domain.SubscriptionReminder;
import com.amansi.vendormanagement.domain.SubscriptionRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Repository
class SubscriptionRepositoryImpl implements SubscriptionRepository {

    private static final RowMapper<BusinessSubscription> SUBSCRIPTION = (rs, rowNum) -> BusinessSubscription.reconstitute(
        (UUID) rs.getObject("business_id"),
        Money.of(rs.getLong("monthly_fee_minor_units"), CurrencyCode.valueOf(rs.getString("currency"))),
        rs.getTimestamp("due_at").toInstant(),
        rs.getBoolean("suspended_for_non_payment"),
        rs.getTimestamp("created_at").toInstant(),
        rs.getTimestamp("updated_at").toInstant(),
        rs.getLong("version"));

    private static final RowMapper<SubscriptionPayment> PAYMENT = (rs, rowNum) -> new SubscriptionPayment(
        (UUID) rs.getObject("id"), (UUID) rs.getObject("business_id"), rs.getInt("months"),
        rs.getLong("amount_minor_units"), rs.getString("currency"), rs.getTimestamp("period_start").toInstant(),
        rs.getTimestamp("period_end").toInstant(), rs.getTimestamp("paid_at").toInstant(), rs.getString("reference"),
        (UUID) rs.getObject("recorded_by"));

    private static final RowMapper<SubscriptionReminder> REMINDER = (rs, rowNum) -> new SubscriptionReminder(
        (UUID) rs.getObject("business_id"), rs.getTimestamp("due_at").toInstant());

    private static final String FIND = "select * from vendormanagement.business_subscription where business_id = ?";

    private static final String OVERVIEW_FROM = """
        from vendormanagement.business_subscription s
        join vendormanagement.business b on b.id = s.business_id
        """;

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    SubscriptionRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.jdbc = adminJdbc;
        this.named = new NamedParameterJdbcTemplate(adminJdbc);
    }

    @Override
    public Optional<BusinessSubscription> find(UUID businessId) {
        return jdbc.query(FIND, SUBSCRIPTION, businessId).stream().findFirst();
    }

    @Override
    public Optional<BusinessSubscription> findForUpdate(UUID businessId) {
        return jdbc.query(FIND + " for update", SUBSCRIPTION, businessId).stream().findFirst();
    }

    @Override
    public void insert(BusinessSubscription subscription) {
        jdbc.update("""
            insert into vendormanagement.business_subscription
                (business_id, monthly_fee_minor_units, currency, due_at, suspended_for_non_payment, created_at, updated_at, version)
            values (?, ?, ?, ?, ?, ?, ?, 0)
            """,
            subscription.businessId(), subscription.monthlyFee().amountMinorUnits(), subscription.monthlyFee().currency().name(),
            Timestamp.from(subscription.dueAt()), subscription.suspendedForNonPayment(),
            Timestamp.from(subscription.createdAt()), Timestamp.from(subscription.updatedAt()));
    }

    @Override
    public boolean update(BusinessSubscription subscription) {
        return jdbc.update("""
            update vendormanagement.business_subscription
            set due_at = ?, suspended_for_non_payment = ?, updated_at = ?, version = version + 1
            where business_id = ? and version = ?
            """,
            Timestamp.from(subscription.dueAt()), subscription.suspendedForNonPayment(),
            Timestamp.from(subscription.updatedAt()), subscription.businessId(), subscription.version()) == 1;
    }

    @Override
    public void insertPayment(SubscriptionPayment payment, @Nullable UUID requestId) {
        jdbc.update("""
            insert into vendormanagement.subscription_payment
                (id, business_id, months, amount_minor_units, currency, period_start, period_end, paid_at, reference,
                 method, recorded_by, created_at, request_id, reference_key)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, 'MANUAL', ?, ?, ?, ?)
            """,
            payment.id(), payment.businessId(), payment.months(), payment.amountMinorUnits(), payment.currency(),
            Timestamp.from(payment.periodStart()), Timestamp.from(payment.periodEnd()), Timestamp.from(payment.paidAt()),
            payment.reference(), payment.recordedBy(), Timestamp.from(payment.paidAt()), requestId,
            payment.referenceKey());
    }

    @Override
    public Optional<SubscriptionPayment> findPaymentByRequestId(UUID businessId, UUID requestId) {
        return jdbc.query(
            "select * from vendormanagement.subscription_payment where business_id = ? and request_id = ?",
            PAYMENT, businessId, requestId).stream().findFirst();
    }

    @Override
    public List<SubscriptionPayment> paymentsOf(UUID businessId) {
        return jdbc.query(
            "select * from vendormanagement.subscription_payment where business_id = ? order by paid_at desc, id",
            PAYMENT, businessId);
    }

    @Override
    public List<UUID> activeBusinessesDueBefore(Instant dueCutoff) {
        return jdbc.query("""
            select s.business_id from vendormanagement.business_subscription s
            join vendormanagement.business b on b.id = s.business_id
            where b.status = 'ACTIVE' and s.due_at <= ?
            order by s.due_at
            """, (rs, rowNum) -> (UUID) rs.getObject("business_id"), Timestamp.from(dueCutoff));
    }

    @Override
    public List<SubscriptionReminder> claimDueSoon(Instant now, Instant dueBy) {
        return jdbc.query("""
            update vendormanagement.business_subscription s set due_soon_reminded_for = s.due_at
            from vendormanagement.business b
            where b.id = s.business_id and b.status = 'ACTIVE' and s.due_at > ? and s.due_at <= ?
              and s.due_soon_reminded_for is distinct from s.due_at
            returning s.business_id, s.due_at
            """, REMINDER, Timestamp.from(now), Timestamp.from(dueBy));
    }

    @Override
    public List<SubscriptionReminder> claimOverdue(Instant now, Instant dueAfter) {
        return jdbc.query("""
            update vendormanagement.business_subscription s set overdue_reminded_for = s.due_at
            from vendormanagement.business b
            where b.id = s.business_id and b.status = 'ACTIVE' and s.due_at <= ? and s.due_at > ?
              and s.overdue_reminded_for is distinct from s.due_at
            returning s.business_id, s.due_at
            """, REMINDER, Timestamp.from(now), Timestamp.from(dueAfter));
    }

    @Override
    public Set<UUID> dueBefore(Collection<UUID> businessIds, Instant dueCutoff) {
        if (businessIds.isEmpty()) {
            return Set.of();
        }
        var found = new HashSet<UUID>();
        named.query(
            "select business_id from vendormanagement.business_subscription where business_id in (:ids) and due_at <= :cutoff",
            new MapSqlParameterSource().addValue("ids", businessIds).addValue("cutoff", Timestamp.from(dueCutoff)),
            rs -> {
                found.add((UUID) rs.getObject("business_id"));
            });
        return found;
    }

    @Override
    public Page<SubscriptionOverview> search(
            SubscriptionFilter filter, Instant now, SubscriptionPolicy policy, PageRequest pageRequest) {
        var conditions = new StringBuilder("true");
        var parameters = new MapSqlParameterSource()
            .addValue("now", Timestamp.from(now))
            .addValue("graceEnd", Timestamp.from(now.minus(policy.grace())))
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        if (filter.status() != null) {
            conditions.append(switch (filter.status()) {
                case CURRENT -> " and s.due_at > :now";
                case GRACE -> " and s.due_at <= :now and s.due_at > :graceEnd";
                case LAPSED -> " and s.due_at <= :graceEnd";
            });
        }
        if (filter.businessName() != null && !filter.businessName().isBlank()) {
            conditions.append(" and b.display_name ilike :name escape '\\'");
            parameters.addValue("name", "%" + filter.businessName().trim()
                .replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%");
        }
        var items = named.query("""
            select s.business_id, b.display_name, b.status, s.monthly_fee_minor_units, s.due_at,
                   s.suspended_for_non_payment,
                   (select max(p.paid_at) from vendormanagement.subscription_payment p where p.business_id = s.business_id) as last_payment_at
            """ + OVERVIEW_FROM + " where " + conditions + " order by s.due_at, b.display_name limit :limit offset :offset",
            parameters,
            (rs, rowNum) -> new SubscriptionOverview(
                (UUID) rs.getObject("business_id"), rs.getString("display_name"),
                BusinessStatus.valueOf(rs.getString("status")), rs.getLong("monthly_fee_minor_units"),
                rs.getTimestamp("due_at").toInstant(), rs.getBoolean("suspended_for_non_payment"),
                rs.getTimestamp("last_payment_at") == null ? null : rs.getTimestamp("last_payment_at").toInstant()));
        var total = named.queryForObject("select count(*) " + OVERVIEW_FROM + " where " + conditions, parameters, Long.class);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }
}
