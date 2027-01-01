package com.amansi.wishlist.infrastructure;

import java.util.Set;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.wishlist.domain.WishlistAddOutcome;
import com.amansi.wishlist.domain.WishlistItem;
import com.amansi.wishlist.domain.WishlistRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.support.TransactionTemplate;

import java.sql.Timestamp;
import java.util.UUID;

@Repository
class JdbcWishlistRepository implements WishlistRepository {

    private final JdbcTemplate jdbc;
    private final TransactionTemplate transaction;

    JdbcWishlistRepository(JdbcTemplate jdbc, TransactionTemplate transaction) {
        this.jdbc = jdbc;
        this.transaction = transaction;
    }

    @Override
    public WishlistAddOutcome addWithinLimit(WishlistItem item, int maxItems) {
        return transaction.execute(status -> {
            jdbc.queryForObject("select pg_advisory_xact_lock(hashtextextended(?, 0))", Object.class, item.customerId().toString());
            if (contains(item.customerId(), item.businessId())) {
                return WishlistAddOutcome.ALREADY_SAVED;
            }
            if (countOf(item.customerId()) >= maxItems) {
                return WishlistAddOutcome.FULL;
            }
            jdbc.update(
                "insert into wishlist.item (customer_id, business_id, created_at) values (?, ?, ?)",
                item.customerId(), item.businessId(), Timestamp.from(item.createdAt()));
            return WishlistAddOutcome.ADDED;
        });
    }

    @Override
    public boolean remove(UUID customerId, UUID businessId) {
        return jdbc.update("delete from wishlist.item where customer_id = ? and business_id = ?", customerId, businessId) > 0;
    }

    @Override
    public boolean contains(UUID customerId, UUID businessId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from wishlist.item where customer_id = ? and business_id = ?)",
            Boolean.class, customerId, businessId));
    }

    @Override
    public Set<UUID> businessIdsOf(UUID customerId) {
        return Set.copyOf(jdbc.queryForList("select business_id from wishlist.item where customer_id = ?", UUID.class, customerId));
    }

    @Override
    public long countOf(UUID customerId) {
        var total = jdbc.queryForObject("select count(*) from wishlist.item where customer_id = ?", Long.class, customerId);
        return total == null ? 0 : total;
    }

    @Override
    public Page<WishlistItem> pageOf(UUID customerId, PageRequest pageRequest) {
        var items = jdbc.query("""
            select customer_id, business_id, created_at from wishlist.item
            where customer_id = ? order by created_at desc, business_id limit ? offset ?
            """,
            (rs, rowNum) -> new WishlistItem(
                rs.getObject("customer_id", UUID.class), rs.getObject("business_id", UUID.class),
                rs.getTimestamp("created_at").toInstant()),
            customerId, pageRequest.size(), pageRequest.offset());
        return new Page<>(items, pageRequest.page(), pageRequest.size(), countOf(customerId));
    }
}
