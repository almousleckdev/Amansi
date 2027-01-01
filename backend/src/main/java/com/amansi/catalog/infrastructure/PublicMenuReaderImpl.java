package com.amansi.catalog.infrastructure;

import java.util.Set;
import com.amansi.catalog.domain.PublicDishSnapshot;
import com.amansi.catalog.domain.PublicMenuReader;
import com.amansi.catalog.domain.PublicMenuSnapshot;
import com.amansi.catalog.domain.PublicMenuGroupSnapshot;
import com.amansi.catalog.domain.PublicOptionGroupSnapshot;
import com.amansi.catalog.domain.PublicOptionSnapshot;
import com.amansi.catalog.domain.PublicProductPreviewSnapshot;
import com.amansi.catalog.domain.PublicProductSnapshot;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.Collection;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

@Repository
class PublicMenuReaderImpl implements PublicMenuReader {

    private static final String PRODUCTS = """
        select id, name, description, base_price_minor_units, base_price_currency, category_id, created_at
        from catalog.product
        where business_id = :businessId and status = 'ACTIVE'
        order by name, id
        """;

    private static final String IMAGES = """
        select product_id, url
        from catalog.product_image
        where business_id = :businessId
        order by position, id
        """;

    private static final String OPTION_GROUPS = """
        select id, product_id, name, required, min_selections, max_selections
        from catalog.option_group
        where business_id = :businessId
        order by display_order, id
        """;

    private static final String OPTIONS = """
        select id, option_group_id, name, price_delta_minor_units, price_delta_currency
        from catalog.option
        where business_id = :businessId
        order by display_order, id
        """;

    private static final String MENU_GROUPS = """
        select id, name
        from catalog.menu_group
        where business_id = :businessId
        order by display_order, id
        """;

    private static final String MENU_GROUP_PRODUCTS = """
        select menu_group_id, product_id
        from catalog.menu_group_product
        where business_id = :businessId
        """;

    private static final String PREVIEWS = """
        select business_id, id, name, base_price_minor_units, base_price_currency, url
        from (
            select p.business_id, p.id, p.name, p.base_price_minor_units, p.base_price_currency, image.url,
                   row_number() over (
                       partition by p.business_id order by placement.first_order nulls last, p.name, p.id) as rank
            from catalog.product p
            join lateral (
                select i.url from catalog.product_image i
                where i.product_id = p.id and i.business_id = p.business_id
                order by i.position, i.id
                limit 1) image on true
            left join lateral (
                select min(g.display_order) as first_order
                from catalog.menu_group_product link
                join catalog.menu_group g on g.id = link.menu_group_id and g.business_id = link.business_id
                where link.product_id = p.id and link.business_id = p.business_id) placement on true
            where p.business_id in (:businessIds) and p.status = 'ACTIVE') ranked
        where rank <= :perBusiness
        order by business_id, rank
        """;

    private static final String DISHES = """
        select p.business_id, p.id, p.name, p.base_price_minor_units, p.base_price_currency,
               (select i.url from catalog.product_image i
                 where i.product_id = p.id and i.business_id = p.business_id
                 order by i.position, i.id limit 1) as url,
               array(select link.menu_group_id from catalog.menu_group_product link
                      where link.product_id = p.id and link.business_id = p.business_id) as group_ids
        from catalog.product p
        where p.business_id in (:businessIds) and p.status = 'ACTIVE'
        order by p.business_id, p.name, p.id
        """;

    private final NamedParameterJdbcTemplate jdbc;

    PublicMenuReaderImpl(JdbcTemplate jdbcTemplate) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbcTemplate);
    }

    @Override
    public List<PublicProductPreviewSnapshot> readPreviews(Collection<UUID> businessIds, int perBusiness) {
        if (businessIds.isEmpty()) return List.of();
        return jdbc.query(
            PREVIEWS, Map.of("businessIds", businessIds, "perBusiness", perBusiness),
            (rs, rowNum) -> new PublicProductPreviewSnapshot(
                (UUID) rs.getObject("business_id"),
                (UUID) rs.getObject("id"),
                rs.getString("name"),
                Money.of(rs.getLong("base_price_minor_units"), CurrencyCode.valueOf(rs.getString("base_price_currency"))),
                rs.getString("url")));
    }

    @Override
    public List<PublicDishSnapshot> readDishes(Collection<UUID> businessIds) {
        if (businessIds.isEmpty()) return List.of();
        return jdbc.query(
            DISHES, Map.of("businessIds", businessIds),
            (rs, rowNum) -> new PublicDishSnapshot(
                (UUID) rs.getObject("business_id"),
                (UUID) rs.getObject("id"),
                rs.getString("name"),
                Money.of(rs.getLong("base_price_minor_units"), CurrencyCode.valueOf(rs.getString("base_price_currency"))),
                rs.getString("url"),
                Set.of((UUID[]) rs.getArray("group_ids").getArray())));
    }

    @Override
    public PublicMenuSnapshot readMenu(TenantId businessId) {
        var params = Map.of("businessId", businessId.value());
        var products = productsOf(params);
        var groupLinks = jdbc.query(MENU_GROUP_PRODUCTS, params, (rs, rowNum) ->
            Map.entry((UUID) rs.getObject("menu_group_id"), (UUID) rs.getObject("product_id")));

        var groups = new ArrayList<PublicMenuGroupSnapshot>();
        var placedProductIds = new HashSet<UUID>();
        jdbc.query(MENU_GROUPS, params, (rs, rowNum) -> Map.entry((UUID) rs.getObject("id"), rs.getString("name")))
            .forEach(group -> {
                var memberIds = groupLinks.stream()
                    .filter(link -> link.getKey().equals(group.getKey()))
                    .map(Map.Entry::getValue)
                    .collect(Collectors.toSet());
                var members = products.values().stream()
                    .filter(product -> memberIds.contains(product.id()))
                    .toList();
                if (!members.isEmpty()) {
                    groups.add(new PublicMenuGroupSnapshot(group.getKey(), group.getValue(), members));
                    members.forEach(member -> placedProductIds.add(member.id()));
                }
            });

        var uncategorized = products.values().stream()
            .filter(product -> !placedProductIds.contains(product.id()))
            .toList();
        return new PublicMenuSnapshot(groups, uncategorized);
    }

    private Map<UUID, PublicProductSnapshot> productsOf(Map<String, UUID> params) {
        var imagesByProduct = new LinkedHashMap<UUID, List<String>>();
        jdbc.query(IMAGES, params, (rs, rowNum) -> Map.entry((UUID) rs.getObject("product_id"), rs.getString("url")))
            .forEach(image -> imagesByProduct.computeIfAbsent(image.getKey(), id -> new ArrayList<>()).add(image.getValue()));

        var optionsByGroup = new LinkedHashMap<UUID, List<PublicOptionSnapshot>>();
        jdbc.query(OPTIONS, params, (rs, rowNum) -> Map.entry(
                (UUID) rs.getObject("option_group_id"),
                new PublicOptionSnapshot(
                    (UUID) rs.getObject("id"),
                    rs.getString("name"),
                    Money.of(rs.getLong("price_delta_minor_units"), CurrencyCode.valueOf(rs.getString("price_delta_currency"))))))
            .forEach(option -> optionsByGroup.computeIfAbsent(option.getKey(), id -> new ArrayList<>()).add(option.getValue()));

        var groupsByProduct = new LinkedHashMap<UUID, List<PublicOptionGroupSnapshot>>();
        jdbc.query(OPTION_GROUPS, params, (rs, rowNum) -> Map.entry(
                (UUID) rs.getObject("product_id"),
                new PublicOptionGroupSnapshot(
                    (UUID) rs.getObject("id"),
                    rs.getString("name"),
                    rs.getBoolean("required"),
                    rs.getInt("min_selections"),
                    rs.getInt("max_selections"),
                    optionsByGroup.getOrDefault((UUID) rs.getObject("id"), List.of()))))
            .forEach(group -> groupsByProduct.computeIfAbsent(group.getKey(), id -> new ArrayList<>()).add(group.getValue()));

        var products = new LinkedHashMap<UUID, PublicProductSnapshot>();
        jdbc.query(PRODUCTS, params, (rs, rowNum) -> new PublicProductSnapshot(
                (UUID) rs.getObject("id"),
                rs.getString("name"),
                rs.getString("description"),
                Money.of(rs.getLong("base_price_minor_units"), CurrencyCode.valueOf(rs.getString("base_price_currency"))),
                (UUID) rs.getObject("category_id"),
                imagesByProduct.getOrDefault((UUID) rs.getObject("id"), List.of()),
                groupsByProduct.getOrDefault((UUID) rs.getObject("id"), List.of()),
                rs.getTimestamp("created_at").toInstant()))
            .forEach(product -> products.put(product.id(), product));
        return products;
    }
}
