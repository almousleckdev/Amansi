package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.AdminOrderFilter;
import com.amansi.cartordering.domain.AdminOrderRepository;
import com.amansi.cartordering.domain.Order;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.Optional;
import java.util.UUID;

@Repository
class AdminOrderRepositoryImpl implements AdminOrderRepository {

    private final JdbcTemplate adminJdbc;
    private final NamedParameterJdbcTemplate named;

    AdminOrderRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.adminJdbc = adminJdbc;
        this.named = new NamedParameterJdbcTemplate(adminJdbc);
    }

    @Override
    public Page<Order> search(AdminOrderFilter filter, PageRequest pageRequest) {
        var conditions = new StringBuilder("true");
        var parameters = new MapSqlParameterSource()
            .addValue("limit", pageRequest.size()).addValue("offset", pageRequest.offset());
        if (!filter.statuses().isEmpty()) {
            conditions.append(" and status in (:statuses)");
            parameters.addValue("statuses", filter.statuses().stream().map(Enum::name).toList());
        }
        if (filter.placedFrom() != null) {
            conditions.append(" and placed_at >= :placedFrom");
            parameters.addValue("placedFrom", Timestamp.from(filter.placedFrom()));
        }
        if (filter.placedBefore() != null) {
            conditions.append(" and placed_at < :placedBefore");
            parameters.addValue("placedBefore", Timestamp.from(filter.placedBefore()));
        }
        var text = filter.text();
        if (text != null && !text.isBlank()) {
            conditions.append(" and (reference ilike :text escape '\\' or business_display_name ilike :text escape '\\')");
            parameters.addValue("text", "%" + escapeLike(text.trim()) + "%");
        }
        var rows = named.query(
            "select " + OrderRows.COLUMNS + " from cartordering.orders where " + conditions
                + " order by placed_at desc, id limit :limit offset :offset",
            parameters, OrderRows::map);
        var total = named.queryForObject(
            "select count(*) from cartordering.orders where " + conditions, parameters, Long.class);
        return new Page<>(OrderRows.hydrate(named, rows), pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public Optional<Order> findById(UUID orderId) {
        var rows = adminJdbc.query(
            "select " + OrderRows.COLUMNS + " from cartordering.orders where id = ?", OrderRows::map, orderId);
        return OrderRows.hydrate(named, rows).stream().findFirst();
    }

    private static String escapeLike(String text) {
        return text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }
}
