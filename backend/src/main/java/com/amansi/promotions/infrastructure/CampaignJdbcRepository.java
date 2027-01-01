package com.amansi.promotions.infrastructure;

import com.amansi.promotions.domain.Campaign;
import com.amansi.promotions.domain.CampaignFilter;
import com.amansi.promotions.domain.CampaignRepository;
import com.amansi.promotions.domain.CampaignStatus;
import com.amansi.promotions.domain.CampaignView;
import com.amansi.promotions.domain.OfferWindow;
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
        select c.*, b.display_name as business_name,
               (select count(*) from promotions.promotion p where p.campaign_id = c.id) as promotions,
               (select count(*) from promotions.coupon k where k.campaign_id = c.id) as coupons,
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
        """;

    private final NamedParameterJdbcTemplate jdbc;

    CampaignJdbcRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void insert(Campaign campaign) {
        jdbc.update("""
            insert into promotions.campaign
                (id, owner, business_id, name, objective, budget_minor_units, valid_from, valid_until, status, created_by, created_at, updated_at)
            values (:id, :owner, :businessId, :name, :objective, :budget, :validFrom, :validUntil, :status, :createdBy, :createdAt, :updatedAt)
            """, parameters(campaign).addValue("createdAt", OfferColumns.timestamp(campaign.createdAt())));
    }

    @Override
    public boolean update(Campaign campaign) {
        return jdbc.update("update promotions.campaign set status = :status, paused_by_platform = :pausedByPlatform, updated_at = :updatedAt where id = :id", parameters(campaign)) == 1;
    }

    @Override
    public Optional<Campaign> findById(UUID id) {
        return jdbc.query(SELECT + " where c.id = :id", new MapSqlParameterSource("id", id), this::viewOf)
            .stream().map(CampaignView::campaign).findFirst();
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
            (UUID) rs.getObject("created_by"), rs.getTimestamp("created_at").toInstant(), rs.getString("name"), rs.getString("objective"),
            OfferColumns.longOrNull(rs, "budget_minor_units"), new OfferWindow(rs.getTimestamp("valid_from").toInstant(), rs.getTimestamp("valid_until").toInstant()),
            CampaignStatus.valueOf(rs.getString("status")), rs.getBoolean("paused_by_platform"), rs.getTimestamp("updated_at").toInstant());
        return new CampaignView(campaign, rs.getString("business_name"), rs.getLong("promotions"), rs.getLong("coupons"), rs.getLong("uses"), rs.getLong("amount_given"));
    }

    private static MapSqlParameterSource parameters(Campaign campaign) {
        return new MapSqlParameterSource()
            .addValue("id", campaign.id()).addValue("owner", campaign.owner().name()).addValue("businessId", campaign.businessId())
            .addValue("name", campaign.name()).addValue("objective", campaign.objective()).addValue("budget", campaign.budget())
            .addValue("validFrom", OfferColumns.timestamp(campaign.window().from()))
            .addValue("validUntil", OfferColumns.timestamp(campaign.window().until()))
            .addValue("status", campaign.status().name()).addValue("pausedByPlatform", campaign.isPausedByPlatform()).addValue("createdBy", campaign.createdBy())
            .addValue("updatedAt", OfferColumns.timestamp(campaign.updatedAt()));
    }
}
