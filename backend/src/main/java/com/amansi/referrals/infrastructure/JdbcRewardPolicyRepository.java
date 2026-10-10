package com.amansi.referrals.infrastructure;

import com.amansi.referrals.domain.RewardKind;
import com.amansi.referrals.domain.RewardPolicy;
import com.amansi.referrals.domain.RewardPolicyRepository;
import com.amansi.referrals.domain.RewardSide;
import com.amansi.referrals.domain.RewardTerms;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcRewardPolicyRepository implements RewardPolicyRepository {

    private static final String COLUMNS = """
        id, side, version, enabled, kind, value, max_discount_minor_units, minimum_order_minor_units, valid_days, created_by,
        created_at
        """;
    private static final RowMapper<RewardPolicy> MAPPER = (rs, rowNum) -> {
        var max = rs.getLong("max_discount_minor_units");
        var hasMax = !rs.wasNull();
        var minimum = rs.getLong("minimum_order_minor_units");
        var hasMinimum = !rs.wasNull();
        return new RewardPolicy(
            rs.getObject("id", UUID.class), RewardSide.valueOf(rs.getString("side")), rs.getInt("version"),
            new RewardTerms(
                rs.getBoolean("enabled"), RewardKind.valueOf(rs.getString("kind")), rs.getLong("value"), hasMax ? max : null,
                hasMinimum ? minimum : null, rs.getInt("valid_days")),
            rs.getObject("created_by", UUID.class), rs.getTimestamp("created_at").toInstant());
    };

    private final JdbcTemplate jdbc;

    JdbcRewardPolicyRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Optional<RewardPolicy> latestOf(RewardSide side) {
        return jdbc.query(
            "select " + COLUMNS + " from referrals.reward_policy where side = ? order by version desc limit 1", MAPPER, side.name())
            .stream().findFirst();
    }

    @Override
    public Optional<RewardPolicy> findById(UUID id) {
        return jdbc.query("select " + COLUMNS + " from referrals.reward_policy where id = ?", MAPPER, id).stream().findFirst();
    }

    @Override
    public void lockSide(RewardSide side) {
        jdbc.queryForObject("select pg_advisory_xact_lock(hashtextextended(?, 0))", Object.class, "referral-policy:" + side);
    }

    @Override
    public void insert(RewardPolicy policy) {
        var terms = policy.terms();
        jdbc.update("""
            insert into referrals.reward_policy (
                id, side, version, enabled, kind, value, max_discount_minor_units, minimum_order_minor_units, valid_days,
                funding, created_by, created_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, 'PLATFORM', ?, ?)
            """,
            policy.id(), policy.side().name(), policy.version(), terms.enabled(), terms.kind().name(), terms.value(),
            terms.maxDiscountMinorUnits(), terms.minimumOrderMinorUnits(), terms.validDays(), policy.createdBy(),
            Timestamp.from(policy.createdAt()));
    }
}
