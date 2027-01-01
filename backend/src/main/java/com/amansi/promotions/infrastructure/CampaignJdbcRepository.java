package com.amansi.promotions.infrastructure;

import java.util.Objects;
import java.util.List;
import java.time.Instant;
import com.amansi.promotions.domain.CampaignOverview;
import com.amansi.promotions.domain.CampaignDetails;
import com.amansi.promotions.domain.Campaign;
import com.amansi.promotions.domain.CampaignFilter;
import com.amansi.promotions.domain.CampaignRepository;
import com.amansi.promotions.domain.CampaignStatus;
import com.amansi.promotions.domain.CampaignView;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Optional;
import java.util.UUID;

class CampaignJdbcRepository implements CampaignRepository {

    private static final String SELECT = """
        select c.*, b.display_name as business_name, f.name as feast_name,
               (select count(*) from promotions.promotion p where p.campaign_id = c.id) as promotions,
               (select count(*) from promotions.coupon k where k.campaign_id = c.id and k.source <> 'GIFT') as coupons,
               (select count(*) from promotions.coupon k where k.campaign_id = c.id and k.source = 'GIFT') as coupons_given,
               (select count(*) from promotions.promotion_application a join promotions.promotion p on p.id = a.promotion_id
                 where p.campaign_id = c.id and a.status <> 'RELEASED')
               + (select count(*) from promotions.coupon_redemption r join promotions.coupon k on k.id = r.coupon_id
                   where k.campaign_id = c.id and r.status <> 'RELEASED') as uses,
               coalesce((select sum(a.amount_minor_units) from promotions.promotion_application a join promotions.promotion p on p.id = a.promotion_id
                          where p.campaign_id = c.id and a.status <> 'RELEASED'), 0)
               + coalesce((select sum(r.amount_minor_units) from promotions.coupon_redemption r join promotions.coupon k on k.id = r.coupon_id
                            where k.campaign_id = c.id and r.status <> 'RELEASED'), 0) as amount_given
        from promotions.campaign c
        left join vendormanagement.business b on b.id = c.business_id
        left join promotions.feast f on f.id = c.feast_id
        """;

    private static final String LIVE_FROM_THE_PLATFORM = """
         where c.owner = 'PLATFORM' and c.status = 'ACTIVE' and c.valid_from <= :now and c.valid_until > :now
        """;

    private static final String TAKING_PART = """
        select count(distinct p.business_id)
        from promotions.promotion p
        join promotions.campaign c on c.feast_id = p.feast_id
        """;

    private final NamedParameterJdbcTemplate jdbc;

    CampaignJdbcRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void insert(Campaign campaign) {
        jdbc.update("""
            insert into promotions.campaign
                (id, owner, business_id, name, objective, budget_minor_units, headline, feast_id, coupon_amount_minor_units, coupon_minimum_order_minor_units, valid_from, valid_until, status, created_by, created_at, updated_at)
            values (:id, :owner, :businessId, :name, :objective, :budget, :headline, :feastId, :couponAmount, :couponMinimumOrder, :validFrom, :validUntil, :status, :createdBy, :createdAt, :updatedAt)
            """, parameters(campaign).addValue("createdAt", OfferColumns.timestamp(campaign.createdAt())));
    }

    @Override
    public boolean update(Campaign campaign) {
        return jdbc.update("""
            update promotions.campaign
            set name = :name, objective = :objective, budget_minor_units = :budget, headline = :headline, feast_id = :feastId,
                coupon_amount_minor_units = :couponAmount, coupon_minimum_order_minor_units = :couponMinimumOrder,
                valid_from = :validFrom, valid_until = :validUntil, status = :status, paused_by_platform = :pausedByPlatform,
                updated_at = :updatedAt
            where id = :id
            """, parameters(campaign)) == 1;
    }

    @Override
    public Optional<Campaign> findById(UUID id) {
        return jdbc.query(SELECT + " where c.id = :id", new MapSqlParameterSource("id", id), this::viewOf)
            .stream().map(CampaignView::campaign).findFirst();
    }

    @Override
    public List<Campaign> liveWithBanner(Instant now) {
        return liveWith("headline", now);
    }

    @Override
    public List<Campaign> liveWithCoupon(Instant now) {
        return liveWith("coupon_amount_minor_units", now);
    }

    private List<Campaign> liveWith(String column, Instant now) {
        return jdbc.query(
                SELECT + LIVE_FROM_THE_PLATFORM + " and c." + column + " is not null order by c.valid_until, c.id", at(now), this::viewOf)
            .stream().map(CampaignView::campaign).toList();
    }

    @Override
    public CampaignOverview overview(Instant now) {
        var running = jdbc.query(SELECT + LIVE_FROM_THE_PLATFORM, at(now), this::viewOf);
        var restaurants = jdbc.queryForObject(
            TAKING_PART + LIVE_FROM_THE_PLATFORM + " and p.status = 'ACTIVE' and p.valid_from <= :now and p.valid_until > :now", at(now), Long.class);
        return new CampaignOverview(
            running.size(),
            running.stream().map(view -> view.campaign().details().budget()).filter(Objects::nonNull).mapToLong(Long::longValue).sum(),
            running.stream().mapToLong(CampaignView::uses).sum(), running.stream().mapToLong(CampaignView::amountGiven).sum(),
            restaurants == null ? 0 : restaurants);
    }

    private static MapSqlParameterSource at(Instant now) {
        return new MapSqlParameterSource("now", OfferColumns.timestamp(now));
    }

    @Override
    public Page<CampaignView> search(CampaignFilter filter, PageRequest pageRequest) {
        var conditions = new StringBuilder(" where true");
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
        if (filter.search() != null && !filter.search().isBlank()) {
            conditions.append(" and (c.name ilike :text escape '\\' or b.display_name ilike :text escape '\\')");
            parameters.addValue("text", "%" + OfferColumns.escapeLike(filter.search().trim()) + "%");
        }
        var items = jdbc.query(SELECT + conditions + " order by c.created_at desc, c.id limit :limit offset :offset", parameters, this::viewOf);
        var total = jdbc.queryForObject(
            "select count(*) from promotions.campaign c left join vendormanagement.business b on b.id = c.business_id" + conditions,
            parameters, Long.class);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    private CampaignView viewOf(ResultSet rs, int rowNum) throws SQLException {
        var campaign = Campaign.restore(
            (UUID) rs.getObject("id"), PromotionOwner.valueOf(rs.getString("owner")), (UUID) rs.getObject("business_id"),
            (UUID) rs.getObject("created_by"), rs.getTimestamp("created_at").toInstant(),
            new CampaignDetails(
                rs.getString("name"), rs.getString("objective"), OfferColumns.longOrNull(rs, "budget_minor_units"),
                OfferColumns.windowOf(rs), rs.getString("headline"), (UUID) rs.getObject("feast_id"),
                OfferColumns.giftTermsOf(rs, "coupon_amount_minor_units", "coupon_minimum_order_minor_units")),
            CampaignStatus.valueOf(rs.getString("status")), rs.getBoolean("paused_by_platform"), rs.getTimestamp("updated_at").toInstant());
        return new CampaignView(
            campaign, rs.getString("business_name"), rs.getString("feast_name"), rs.getLong("promotions"), rs.getLong("coupons"),
            rs.getLong("coupons_given"), rs.getLong("uses"), rs.getLong("amount_given"));
    }

    private static MapSqlParameterSource parameters(Campaign campaign) {
        var details = campaign.details();
        var coupon = details.coupon();
        return new MapSqlParameterSource()
            .addValue("id", campaign.id()).addValue("owner", campaign.owner().name()).addValue("businessId", campaign.businessId())
            .addValue("name", details.name()).addValue("objective", details.objective()).addValue("budget", details.budget())
            .addValue("couponAmount", coupon == null ? null : coupon.amount())
            .addValue("couponMinimumOrder", coupon == null ? null : coupon.minimumOrder())
            .addValue("headline", details.headline()).addValue("feastId", details.feastId())
            .addValue("validFrom", OfferColumns.timestamp(details.window().from()))
            .addValue("validUntil", OfferColumns.timestamp(details.window().until()))
            .addValue("status", campaign.status().name()).addValue("pausedByPlatform", campaign.isPausedByPlatform()).addValue("createdBy", campaign.createdBy())
            .addValue("updatedAt", OfferColumns.timestamp(campaign.updatedAt()));
    }
}
