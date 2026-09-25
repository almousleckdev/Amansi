package com.amansi.catalog.infrastructure;

import com.amansi.catalog.domain.PublicMenuReader;
import com.amansi.catalog.domain.PublicMenuSnapshot;
import com.amansi.catalog.domain.PublicMenuSnapshot.PublicMenuGroupSnapshot;
import com.amansi.catalog.domain.PublicMenuSnapshot.PublicOptionGroupSnapshot;
import com.amansi.catalog.domain.PublicMenuSnapshot.PublicOptionSnapshot;
import com.amansi.catalog.domain.PublicMenuSnapshot.PublicProductSnapshot;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Repository
class PublicMenuReaderImpl implements PublicMenuReader {

    private static final String PRODUCTS = """
        select id, name, description, base_price_minor_units, base_price_currency, category_id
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

    private final NamedParameterJdbcTemplate jdbc;

    PublicMenuReaderImpl(JdbcTemplate jdbcTemplate) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbcTemplate);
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
                var members = groupLinks.stream()
                    .filter(link -> link.getKey().equals(group.getKey()))
                    .map(link -> products.get(link.getValue()))
                    .filter(product -> product != null)
                    .sorted(Comparator.comparing(PublicProductSnapshot::name).thenComparing(PublicProductSnapshot::id))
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
                groupsByProduct.getOrDefault((UUID) rs.getObject("id"), List.of())))
            .forEach(product -> products.put(product.id(), product));
        return products;
    }
}
