package com.amansi.referrals.infrastructure;

import com.amansi.referrals.domain.ReferralReward;
import com.amansi.referrals.domain.ReferralRewardRepository;
import com.amansi.referrals.domain.RewardSide;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcReferralRewardRepository implements ReferralRewardRepository {

    private static final String COLUMNS = "id, referral_id, side, beneficiary_customer_id, coupon_id, policy_id, issued_at";
    private static final RowMapper<ReferralReward> MAPPER = (rs, rowNum) -> new ReferralReward(
        rs.getObject("id", UUID.class), rs.getObject("referral_id", UUID.class), RewardSide.valueOf(rs.getString("side")),
        rs.getObject("beneficiary_customer_id", UUID.class), rs.getObject("coupon_id", UUID.class),
        rs.getObject("policy_id", UUID.class), rs.getTimestamp("issued_at").toInstant());

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    JdbcReferralRewardRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public boolean insert(ReferralReward reward) {
        return jdbc.update("""
            insert into referrals.reward (id, referral_id, side, beneficiary_customer_id, coupon_id, policy_id, issued_at)
            values (?, ?, ?, ?, ?, ?, ?)
            on conflict do nothing
            """,
            reward.id(), reward.referralId(), reward.side().name(), reward.beneficiaryCustomerId(), reward.couponId(),
            reward.policyId(), Timestamp.from(reward.issuedAt())) > 0;
    }

    @Override
    public Optional<ReferralReward> findOf(UUID referralId, RewardSide side) {
        return jdbc.query(
            "select " + COLUMNS + " from referrals.reward where referral_id = ? and side = ?", MAPPER, referralId, side.name())
            .stream().findFirst();
    }

    @Override
    public List<ReferralReward> findOfReferrals(Collection<UUID> referralIds) {
        if (referralIds.isEmpty()) {
            return List.of();
        }
        return named.query(
            "select " + COLUMNS + " from referrals.reward where referral_id in (:ids)",
            new MapSqlParameterSource("ids", referralIds), MAPPER);
    }

    @Override
    public List<ReferralReward> findOfBeneficiary(UUID beneficiaryCustomerId) {
        return jdbc.query(
            "select " + COLUMNS + " from referrals.reward where beneficiary_customer_id = ? order by issued_at desc, id",
            MAPPER, beneficiaryCustomerId);
    }
}
