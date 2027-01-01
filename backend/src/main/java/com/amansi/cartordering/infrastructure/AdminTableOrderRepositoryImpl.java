package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.AdminTableOrder;
import com.amansi.cartordering.domain.AdminTableOrderRepository;
import com.amansi.cartordering.domain.PaymentMethod;
import com.amansi.cartordering.domain.TableOrder;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Repository
class AdminTableOrderRepositoryImpl implements AdminTableOrderRepository {

    private final NamedParameterJdbcTemplate named;

    AdminTableOrderRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.named = new NamedParameterJdbcTemplate(adminJdbc);
    }

    @Override
    public Page<AdminTableOrder> search(@Nullable PaymentMethod payment, @Nullable String text, PageRequest pageRequest) {
        var conditions = new StringBuilder(" where kind = 'TABLE'");
        var parameters = new MapSqlParameterSource()
            .addValue("limit", pageRequest.size()).addValue("offset", pageRequest.offset());
        if (payment != null) {
            conditions.append(" and payment_method = :payment");
            parameters.addValue("payment", payment.name());
        }
        if (text != null && !text.isBlank()) {
            conditions.append(" and (reference ilike :text escape '\\' or business_display_name ilike :text escape '\\')");
            parameters.addValue("text", SearchText.containing(text));
        }
        var orders = TableOrderRows.withLines(named, named.query(
            TableOrderRows.SELECT + conditions + " order by placed_at desc, id limit :limit offset :offset", parameters,
            TableOrderRows::map));
        var total = named.queryForObject("select count(*) from cartordering.orders" + conditions, parameters, Long.class);
        var tables = tableNumbersOf(orders);
        return new Page<>(
            orders.stream().map(order -> new AdminTableOrder(order, tables.get(order.visitId()))).toList(),
            pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    private Map<UUID, Integer> tableNumbersOf(List<TableOrder> orders) {
        var numbers = new HashMap<UUID, Integer>();
        if (orders.isEmpty()) {
            return numbers;
        }
        named.query(
            "select id, table_number from cartordering.table_visit where id in (:ids)",
            new MapSqlParameterSource("ids", orders.stream().map(TableOrder::visitId).distinct().toList()),
            (RowCallbackHandler) rs -> numbers.put(rs.getObject("id", UUID.class), rs.getInt("table_number")));
        return numbers;
    }
}
