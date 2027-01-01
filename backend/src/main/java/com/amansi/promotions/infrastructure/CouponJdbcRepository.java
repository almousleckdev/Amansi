package com.amansi.promotions.infrastructure;

import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.CouponDetails;
import com.amansi.promotions.domain.CouponRepository;
import com.amansi.promotions.domain.CouponSource;
import com.amansi.promotions.domain.CouponView;
import com.amansi.promotions.domain.OfferFilter;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

class CouponJdbcRepository implements CouponRepository {

    private static final String SELECT = """
        select c.*, b.display_name as business_name,
               (select count(*) from promotions.coupon_redemption r where r.coupon_id = c.id and r.status <> 'RELEASED') as uses,
               coalesce((select sum(r.amount_minor_units) from promotions.coupon_redemption r
                         where r.coupon_id = c.id and r.status <> 'RELEASED'), 0) as amount_given
        from promotions.coupon c
        left join vendormanagement.business b on b.id = c.business_id
        """;

    private final NamedParameterJdbcTemplate jdbc;

    CouponJdbcRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean insert(Coupon coupon) {
        return jdbc.update("""
                insert into promotions.coupon
                    (id, code, source, owner, business_id, campaign_id, description, target, kind, value, max_discount_minor_units,
                     minimum_order_minor_units, funding, platform_share_basis_points, valid_from, valid_until, usage_limit_total,
                     usage_limit_per_customer, listed, status, created_by, approved_by, approved_at, rejection_reason, paused_by_platform, pause_reason, created_at, updated_at,
                     holder_customer_id, referral_id)
                values (:id, :code, :source, :owner, :businessId, :campaignId, :description, :target, :kind, :value, :maxDiscount,
                        :minimumOrder, :funding, :share, :validFrom, :validUntil, :usageLimitTotal, :usageLimitPerCustomer, :listed, :status,
                        :createdBy, :approvedBy, :approvedAt, :rejectionReason, :pausedByPlatform, :pauseReason, :createdAt, :updatedAt,
                        :holderCustomerId, :referralId)
                on conflict do nothing
                """, parameters(coupon).addValue("createdAt", OfferColumns.timestamp(coupon.createdAt()))) == 1;
    }

    @Override
    public boolean update(Coupon coupon) {
        try {
            return jdbc.update("""
                update promotions.coupon set
                    code = :code, campaign_id = :campaignId, description = :description, target = :target, kind = :kind, value = :value,
                    max_discount_minor_units = :maxDiscount, minimum_order_minor_units = :minimumOrder, funding = :funding,
                    platform_share_basis_points = :share, valid_from = :validFrom, valid_until = :validUntil,
                    usage_limit_total = :usageLimitTotal, usage_limit_per_customer = :usageLimitPerCustomer, listed = :listed, status = :status,
                    approved_by = :approvedBy, approved_at = :approvedAt, rejection_reason = :rejectionReason, paused_by_platform = :pausedByPlatform,
                    pause_reason = :pauseReason, updated_at = :updatedAt
                where id = :id
                """, parameters(coupon)) == 1;
        } catch (DuplicateKeyException duplicate) {
            return false;
        }
    }

    @Override
    public Optional<Coupon> findById(UUID id) {
        return jdbc.query(SELECT + " where c.id = :id", new MapSqlParameterSource("id", id), this::viewOf)
            .stream().map(CouponView::coupon).findFirst();
    }

    @Override
    public Optional<Coupon> findOfReferral(UUID referralId, UUID holderCustomerId) {
        return jdbc.query(
                SELECT + " where c.referral_id = :referral and c.holder_customer_id = :holder",
                new MapSqlParameterSource("referral", referralId).addValue("holder", holderCustomerId), this::viewOf)
            .stream().map(CouponView::coupon).findFirst();
    }

    @Override
    public List<CouponView> findHeldBy(UUID customerId, int limit) {
        return jdbc.query(
            SELECT + " where c.holder_customer_id = :holder order by c.created_at desc, c.id limit :limit",
            new MapSqlParameterSource("holder", customerId).addValue("limit", limit), this::viewOf);
    }

    @Override
    public List<CouponView> findViews(Collection<UUID> ids) {
        if (ids.isEmpty()) {
            return List.of();
        }
        return jdbc.query(SELECT + " where c.id in (:ids)", new MapSqlParameterSource("ids", ids), this::viewOf);
    }

    @Override
    public Map<String, Coupon> findByCodes(Collection<String> codes) {
        var found = new HashMap<String, Coupon>();
        if (codes.isEmpty()) {
            return found;
        }
        jdbc.query(SELECT + " where c.code in (:codes)", new MapSqlParameterSource("codes", codes), this::viewOf)
            .forEach(view -> found.put(view.coupon().code(), view.coupon()));
        return found;
    }

    @Override
    public List<Coupon> liveListed(Instant now) {
        return jdbc.query(SELECT + """
             left join promotions.campaign k on k.id = c.campaign_id
             where c.status = 'ACTIVE' and c.listed and c.valid_from <= :now and c.valid_until > :now
               and (c.campaign_id is null or (k.status = 'ACTIVE' and k.valid_from <= :now and k.valid_until > :now))
            """, new MapSqlParameterSource("now", OfferColumns.timestamp(now)), this::viewOf)
            .stream().map(CouponView::coupon).toList();
    }

    @Override
    public Page<CouponView> search(OfferFilter filter, PageRequest pageRequest) {
        var conditions = new StringBuilder(" where c.holder_customer_id is null");
        var parameters = new MapSqlParameterSource()
            .addValue("limit", pageRequest.size()).addValue("offset", pageRequest.offset());
        if (filter.status() != null) {
            conditions.append(" and c.status = :status");
            parameters.addValue("status", filter.status().name());
        }
        if (filter.hidingRemoved()) {
            conditions.append(" and c.removed_at is null");
        }
        if (filter.owner() != null) {
            conditions.append(" and c.owner = :owner");
            parameters.addValue("owner", filter.owner().name());
        }
        if (filter.funding() != null) {
            conditions.append(" and c.funding = :funding");
            parameters.addValue("funding", filter.funding().name());
        }
        if (filter.search() != null && !filter.search().isBlank()) {
            conditions.append(" and (c.code ilike :text escape '\\' or c.description ilike :text escape '\\' or b.display_name ilike :text escape '\\')");
            parameters.addValue("text", "%" + OfferColumns.escapeLike(filter.search().trim()) + "%");
        }
        var items = jdbc.query(
            SELECT + conditions + " order by c.created_at desc, c.id limit :limit offset :offset",
            parameters, this::viewOf);
        var total = jdbc.queryForObject(
            "select count(*) from promotions.coupon c left join vendormanagement.business b on b.id = c.business_id" + conditions,
            parameters, Long.class);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    private CouponView viewOf(ResultSet rs, int rowNum) throws SQLException {
        var details = new CouponDetails(
            rs.getString("code"), (UUID) rs.getObject("campaign_id"), rs.getString("description"), OfferColumns.termsOf(rs),
            OfferColumns.fundingOf(rs), OfferColumns.windowOf(rs), OfferColumns.intOrNull(rs, "usage_limit_total"),
            OfferColumns.intOrNull(rs, "usage_limit_per_customer"), rs.getBoolean("listed"));
        var coupon = Coupon.restoreHeld(
            (UUID) rs.getObject("id"), CouponSource.valueOf(rs.getString("source")), PromotionOwner.valueOf(rs.getString("owner")),
            (UUID) rs.getObject("business_id"), (UUID) rs.getObject("created_by"), (UUID) rs.getObject("holder_customer_id"),
            (UUID) rs.getObject("referral_id"), rs.getTimestamp("created_at").toInstant(),
            OfferColumns.lifecycleOf(rs), details, rs.getTimestamp("updated_at").toInstant());
        return new CouponView(coupon, rs.getString("business_name"), rs.getLong("uses"), rs.getLong("amount_given"));
    }

    private static MapSqlParameterSource parameters(Coupon coupon) {
        var details = coupon.details();
        var lifecycle = coupon.lifecycle();
        return OfferColumns.termsParameters(details.terms(), details.funding(), details.window())
            .addValue("id", coupon.id()).addValue("code", coupon.code()).addValue("source", coupon.source().name())
            .addValue("owner", coupon.owner().name()).addValue("businessId", coupon.businessId())
            .addValue("holderCustomerId", coupon.holderCustomerId()).addValue("referralId", coupon.referralId())
            .addValue("campaignId", details.campaignId()).addValue("description", details.description())
            .addValue("usageLimitTotal", details.usageLimitTotal()).addValue("usageLimitPerCustomer", details.usageLimitPerCustomer()).addValue("listed", details.listed())
            .addValue("status", lifecycle.status().name()).addValue("createdBy", coupon.createdBy())
            .addValue("approvedBy", lifecycle.approvedBy())
            .addValue("approvedAt", lifecycle.approvedAt() == null ? null : OfferColumns.timestamp(lifecycle.approvedAt()))
            .addValue("rejectionReason", lifecycle.rejectionReason()).addValue("pauseReason", lifecycle.pauseReason())
            .addValue("pausedByPlatform", lifecycle.isPausedByPlatform())
            .addValue("updatedAt", OfferColumns.timestamp(coupon.updatedAt()));
    }
}
