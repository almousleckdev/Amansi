package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.Cart;
import com.amansi.cartordering.domain.CartLine;
import com.amansi.cartordering.domain.CartRepository;
import com.amansi.cartordering.domain.CartStatus;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Repository
class CartRepositoryImpl implements CartRepository {

    private record CartRow(
        UUID id, UUID customerId, UUID businessId, UUID locationId, CartStatus status, Instant createdAt,
        Instant updatedAt) {
    }

    private final JdbcTemplate jdbc;

    CartRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Optional<Cart> findActiveByCustomerId(UUID customerId) {
        var rows = jdbc.query("""
            select id, customer_id, business_id, location_id, status, created_at, updated_at
            from cartordering.cart
            where customer_id = ? and status = 'ACTIVE'
            """,
            (rs, rowNum) -> new CartRow(
                (UUID) rs.getObject("id"),
                (UUID) rs.getObject("customer_id"),
                (UUID) rs.getObject("business_id"),
                (UUID) rs.getObject("location_id"),
                CartStatus.valueOf(rs.getString("status")),
                rs.getTimestamp("created_at").toInstant(),
                rs.getTimestamp("updated_at").toInstant()),
            customerId);
        if (rows.isEmpty()) {
            return Optional.empty();
        }
        var row = rows.get(0);
        return Optional.of(Cart.reconstitute(
            row.id(), row.customerId(), row.businessId(), row.locationId(), row.status(), linesOf(row.id()),
            row.createdAt(), row.updatedAt()));
    }

    @Override
    public void save(Cart cart) {
        var affected = jdbc.update("""
            insert into cartordering.cart (id, customer_id, business_id, location_id, status, created_at, updated_at)
            values (?, ?, ?, ?, ?, ?, ?)
            on conflict (id) do update set
                status = excluded.status,
                updated_at = excluded.updated_at
            where cartordering.cart.customer_id = excluded.customer_id
            """,
            cart.id(), cart.customerId(), cart.businessId(), cart.locationId(), cart.status().name(),
            Timestamp.from(cart.createdAt()), Timestamp.from(cart.updatedAt()));
        if (affected != 1) {
            throw new IllegalStateException("cart was not saved because it belongs to another customer");
        }
        jdbc.update("""
            delete from cartordering.cart_line_option
            where cart_line_id in (select id from cartordering.cart_line where cart_id = ?)
            """, cart.id());
        jdbc.update("delete from cartordering.cart_line where cart_id = ?", cart.id());
        for (var line : cart.lines()) {
            jdbc.update("""
                insert into cartordering.cart_line
                    (id, cart_id, business_id, product_id, quantity, unit_price_minor_units, unit_price_currency,
                     created_at, updated_at)
                values (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                line.id(), cart.id(), cart.businessId(), line.productId(), line.quantity(),
                line.unitPrice().amountMinorUnits(), line.unitPrice().currency().name(),
                Timestamp.from(line.createdAt()), Timestamp.from(line.updatedAt()));
            for (var optionId : line.optionIds()) {
                jdbc.update("""
                    insert into cartordering.cart_line_option (id, cart_line_id, business_id, option_id)
                    values (?, ?, ?, ?)
                    """, UUID.randomUUID(), line.id(), cart.businessId(), optionId);
            }
        }
    }

    @Override
    public void lockCartsOf(UUID customerId) {
        jdbc.query(
            "select pg_advisory_xact_lock(hashtextextended(?, 0))",
            (RowCallbackHandler) rs -> { },
            "cart:" + customerId);
    }

    private List<CartLine> linesOf(UUID cartId) {
        var optionsByLine = new HashMap<UUID, Set<UUID>>();
        jdbc.query("""
            select o.cart_line_id, o.option_id
            from cartordering.cart_line_option o
            join cartordering.cart_line l on l.id = o.cart_line_id
            where l.cart_id = ?
            """,
            (RowCallbackHandler) rs -> optionsByLine
                .computeIfAbsent((UUID) rs.getObject("cart_line_id"), id -> new LinkedHashSet<>())
                .add((UUID) rs.getObject("option_id")),
            cartId);
        Map<UUID, Set<UUID>> options = optionsByLine;
        return jdbc.query("""
            select id, product_id, quantity, unit_price_minor_units, unit_price_currency, created_at, updated_at
            from cartordering.cart_line
            where cart_id = ?
            order by created_at, id
            """,
            (rs, rowNum) -> CartLine.reconstitute(
                (UUID) rs.getObject("id"),
                (UUID) rs.getObject("product_id"),
                options.getOrDefault((UUID) rs.getObject("id"), Set.of()),
                rs.getInt("quantity"),
                Money.of(rs.getLong("unit_price_minor_units"), CurrencyCode.valueOf(rs.getString("unit_price_currency"))),
                rs.getTimestamp("created_at").toInstant(),
                rs.getTimestamp("updated_at").toInstant()),
            cartId);
    }
}
