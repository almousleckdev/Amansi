package com.amansi.promotions.infrastructure;

import java.util.Collection;
import com.amansi.promotions.domain.FundingParty;
import com.amansi.promotions.domain.OfferFilter;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionAudience;
import com.amansi.promotions.domain.PromotionDetails;
import com.amansi.promotions.domain.PromotionOccasion;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.promotions.domain.PromotionRepository;
import com.amansi.promotions.domain.PromotionResults;
import com.amansi.promotions.domain.PromotionScope;
import com.amansi.promotions.domain.PromotionSelection;
import com.amansi.promotions.domain.PromotionView;
import com.amansi.promotions.domain.SelectionKind;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

class PromotionJdbcRepository implements PromotionRepository {

    private static final String SELECT = """
        select p.*, b.display_name as business_name, usage.uses, usage.amount_given, usage.sales, usage.new_customers,
               array(select l.location_id from promotions.promotion_location l where l.promotion_id = p.id) as location_ids,
               array(select i.item_id from promotions.promotion_item i where i.promotion_id = p.id) as item_ids
        from promotions.promotion p
        left join vendormanagement.business b on b.id = p.business_id
        cross join lateral (
            select count(*) as uses, coalesce(sum(a.amount_minor_units), 0) as amount_given,
                   case when count(*) = count(a.food_subtotal_minor_units)
                        then coalesce(sum(a.food_subtotal_minor_units), 0) end as sales,
                   case when count(*) = count(a.first_at_restaurant)
                        then count(distinct a.customer_id) filter (where a.first_at_restaurant) end as new_customers
            from promotions.promotion_application a
            where a.promotion_id = p.id and a.status <> 'RELEASED') usage
        """;

    private static final String LIVE = """
         left join promotions.campaign c on c.id = p.campaign_id
         where p.status = 'ACTIVE' and p.valid_from <= :now and p.valid_until > :now
           and (p.campaign_id is null or (c.status = 'ACTIVE' and c.valid_from <= :now and c.valid_until > :now))
        """;

    private final NamedParameterJdbcTemplate jdbc;

    PromotionJdbcRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void insert(Promotion promotion) {
        jdbc.update("""
            insert into promotions.promotion
                (id, owner, business_id, campaign_id, name, description, scope, audience, target, kind, value,
                 max_discount_minor_units, minimum_order_minor_units, funding, platform_share_basis_points, per_customer_limit,
                 total_usage_limit, total_budget_minor_units, valid_from, valid_until, priority, status, created_by, approved_by,
                 approved_at, rejection_reason, paused_by_platform, pause_reason, occasion, selection,
                 active_days, active_from, active_until, feast_id, created_at, updated_at)
            values (:id, :owner, :businessId, :campaignId, :name, :description, :scope, :audience, :target, :kind, :value,
                    :maxDiscount, :minimumOrder, :funding, :share, :perCustomerLimit, :totalUsageLimit, :totalBudget, :validFrom,
                    :validUntil, :priority, :status, :createdBy, :approvedBy, :approvedAt, :rejectionReason, :pausedByPlatform, :pauseReason, :occasion,
                    :selection, cast(:activeDays as text[]), :activeFrom, :activeUntil, :feastId, :createdAt, :updatedAt)
            """, parameters(promotion).addValue("createdAt", OfferColumns.timestamp(promotion.createdAt())));
        replaceLocations(promotion);
        replaceItems(promotion);
    }

    @Override
    public boolean update(Promotion promotion) {
        var updated = jdbc.update("""
            update promotions.promotion set
                campaign_id = :campaignId, name = :name, description = :description, scope = :scope, audience = :audience,
                target = :target, kind = :kind, value = :value, max_discount_minor_units = :maxDiscount,
                minimum_order_minor_units = :minimumOrder, funding = :funding, platform_share_basis_points = :share,
                per_customer_limit = :perCustomerLimit, total_usage_limit = :totalUsageLimit, total_budget_minor_units = :totalBudget,
                valid_from = :validFrom, valid_until = :validUntil, priority = :priority, status = :status, approved_by = :approvedBy,
                approved_at = :approvedAt, rejection_reason = :rejectionReason, paused_by_platform = :pausedByPlatform,
                pause_reason = :pauseReason, occasion = :occasion, selection = :selection, active_days = cast(:activeDays as text[]),
                active_from = :activeFrom, active_until = :activeUntil, feast_id = :feastId, updated_at = :updatedAt
            where id = :id
            """, parameters(promotion)) == 1;
        if (updated) {
            replaceLocations(promotion);
            replaceItems(promotion);
        }
        return updated;
    }

    @Override
    public Optional<Promotion> findById(UUID id) {
        return jdbc.query(SELECT + " where p.id = :id", new MapSqlParameterSource("id", id), this::viewOf)
            .stream().map(PromotionView::promotion).findFirst();
    }

    @Override
    public Page<PromotionView> search(OfferFilter filter, PageRequest pageRequest) {
        var conditions = new StringBuilder(" where true");
        var parameters = new MapSqlParameterSource()
            .addValue("limit", pageRequest.size()).addValue("offset", pageRequest.offset());
        if (filter.status() != null) {
            conditions.append(" and p.status = :status");
            parameters.addValue("status", filter.status().name());
        }
        if (filter.hidingRemoved()) {
            conditions.append(" and p.removed_at is null");
        }
        if (filter.owner() != null) {
            conditions.append(" and p.owner = :owner");
            parameters.addValue("owner", filter.owner().name());
        }
        if (filter.funding() != null) {
            conditions.append(" and p.funding = :funding");
            parameters.addValue("funding", filter.funding().name());
        }
        if (filter.search() != null && !filter.search().isBlank()) {
            conditions.append(" and (p.name ilike :text escape '\\' or b.display_name ilike :text escape '\\')");
            parameters.addValue("text", "%" + OfferColumns.escapeLike(filter.search().trim()) + "%");
        }
        var items = jdbc.query(
            SELECT + conditions + " order by p.created_at desc, p.id limit :limit offset :offset",
            parameters, this::viewOf);
        var total = jdbc.queryForObject(
            "select count(*) from promotions.promotion p left join vendormanagement.business b on b.id = p.business_id" + conditions,
            parameters, Long.class);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public List<Promotion> liveAt(UUID businessId, UUID locationId, Instant now) {
        return promotionsWhere(LIVE + """
             and (p.business_id is null or p.business_id = :business)
             and (p.scope <> 'LOCATIONS' or exists (
                 select 1 from promotions.promotion_location l where l.promotion_id = p.id and l.location_id = :location))
            """, at(now).addValue("business", businessId).addValue("location", locationId));
    }

    @Override
    public List<Promotion> liveEverywhere(Instant now) {
        return promotionsWhere(LIVE, at(now));
    }

    @Override
    public List<Promotion> liveOf(Collection<UUID> businessIds, Instant now) {
        return businessIds.isEmpty()
            ? List.of() : promotionsWhere(LIVE + " and p.business_id in (:businesses)", at(now).addValue("businesses", businessIds));
    }

    @Override
    public List<Promotion> publishedOf(UUID businessId, Instant now) {
        return promotionsWhere(
            " where p.business_id = :business and p.status = 'ACTIVE' and p.valid_until > :now", at(now).addValue("business", businessId));
    }

    private List<Promotion> promotionsWhere(String conditions, MapSqlParameterSource parameters) {
        return jdbc.query(SELECT + conditions, parameters, this::viewOf).stream().map(PromotionView::promotion).toList();
    }

    private static MapSqlParameterSource at(Instant now) {
        return new MapSqlParameterSource("now", OfferColumns.timestamp(now));
    }

    private PromotionView viewOf(ResultSet rs, int rowNum) throws SQLException {
        var details = new PromotionDetails(
            (UUID) rs.getObject("campaign_id"), rs.getString("name"), rs.getString("description"),
            PromotionScope.valueOf(rs.getString("scope")), OfferColumns.idsOf(rs, "location_ids"), PromotionAudience.valueOf(rs.getString("audience")),
            OfferColumns.termsOf(rs), OfferColumns.fundingOf(rs), OfferColumns.intOrNull(rs, "per_customer_limit"),
            OfferColumns.intOrNull(rs, "total_usage_limit"), OfferColumns.longOrNull(rs, "total_budget_minor_units"),
            OfferColumns.windowOf(rs), rs.getInt("priority"), PromotionOccasion.valueOf(rs.getString("occasion")),
            new PromotionSelection(SelectionKind.valueOf(rs.getString("selection")), OfferColumns.idsOf(rs, "item_ids")),
            OfferColumns.hoursOf(rs), (UUID) rs.getObject("feast_id"));
        var promotion = Promotion.restore(
            (UUID) rs.getObject("id"), PromotionOwner.valueOf(rs.getString("owner")), (UUID) rs.getObject("business_id"),
            (UUID) rs.getObject("created_by"), rs.getTimestamp("created_at").toInstant(), OfferColumns.lifecycleOf(rs), details,
            rs.getTimestamp("updated_at").toInstant());
        return new PromotionView(promotion, rs.getString("business_name"), new PromotionResults(
            rs.getLong("uses"), rs.getLong("amount_given"), OfferColumns.longOrNull(rs, "sales"),
            OfferColumns.longOrNull(rs, "new_customers")));
    }

    private void replaceLocations(Promotion promotion) {
        jdbc.update("delete from promotions.promotion_location where promotion_id = :id", new MapSqlParameterSource("id", promotion.id()));
        for (var locationId : promotion.details().locationIds()) {
            jdbc.update(
                "insert into promotions.promotion_location (promotion_id, location_id) values (:id, :location)",
                new MapSqlParameterSource().addValue("id", promotion.id()).addValue("location", locationId));
        }
    }

    private void replaceItems(Promotion promotion) {
        jdbc.update("delete from promotions.promotion_item where promotion_id = :id", new MapSqlParameterSource("id", promotion.id()));
        jdbc.batchUpdate(
            "insert into promotions.promotion_item (promotion_id, business_id, item_id) values (:id, :business, :item)",
            promotion.selection().itemIds().stream()
                .map(itemId -> new MapSqlParameterSource()
                    .addValue("id", promotion.id()).addValue("business", promotion.businessId()).addValue("item", itemId))
                .toArray(MapSqlParameterSource[]::new));
    }

    private static MapSqlParameterSource parameters(Promotion promotion) {
        var details = promotion.details();
        var lifecycle = promotion.lifecycle();
        return OfferColumns.termsParameters(details.terms(), details.funding(), details.window())
            .addValues(OfferColumns.hoursParameters(details.hours()).getValues())
            .addValue("occasion", details.occasion().name()).addValue("selection", details.selection().kind().name())
            .addValue("feastId", details.feastId())
            .addValue("id", promotion.id()).addValue("owner", promotion.owner().name())
            .addValue("businessId", promotion.businessId()).addValue("campaignId", details.campaignId())
            .addValue("name", details.name()).addValue("description", details.description())
            .addValue("scope", details.scope().name()).addValue("audience", details.audience().name())
            .addValue("perCustomerLimit", details.perCustomerLimit()).addValue("totalUsageLimit", details.totalUsageLimit())
            .addValue("totalBudget", details.totalBudget()).addValue("priority", details.priority())
            .addValue("status", lifecycle.status().name()).addValue("createdBy", promotion.createdBy())
            .addValue("approvedBy", lifecycle.approvedBy())
            .addValue("approvedAt", lifecycle.approvedAt() == null ? null : OfferColumns.timestamp(lifecycle.approvedAt()))
            .addValue("rejectionReason", lifecycle.rejectionReason()).addValue("pauseReason", lifecycle.pauseReason())
            .addValue("pausedByPlatform", lifecycle.isPausedByPlatform())
            .addValue("updatedAt", OfferColumns.timestamp(promotion.updatedAt()));
    }
}
