package com.amansi.footprint.infrastructure;

import com.amansi.footprint.domain.FootprintRepository;
import com.amansi.footprint.domain.FootprintVisit;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.support.TransactionTemplate;

import java.sql.Timestamp;
import java.util.UUID;

@Repository
class JdbcFootprintRepository implements FootprintRepository {

    private final JdbcTemplate jdbc;
    private final TransactionTemplate transaction;

    JdbcFootprintRepository(JdbcTemplate jdbc, TransactionTemplate transaction) {
        this.jdbc = jdbc;
        this.transaction = transaction;
    }

    @Override
    public void recordKeepingNewest(FootprintVisit visit, int maxVisits) {
        transaction.executeWithoutResult(status -> {
            jdbc.update("""
                insert into footprint.visit (customer_id, business_id, last_viewed_at) values (?, ?, ?)
                on conflict (customer_id, business_id) do update set last_viewed_at = excluded.last_viewed_at
                """,
                visit.customerId(), visit.businessId(), Timestamp.from(visit.lastViewedAt()));
            jdbc.update("""
                delete from footprint.visit where customer_id = ? and business_id not in (
                    select business_id from footprint.visit where customer_id = ?
                    order by last_viewed_at desc, business_id limit ?)
                """,
                visit.customerId(), visit.customerId(), maxVisits);
        });
    }

    @Override
    public boolean remove(UUID customerId, UUID businessId) {
        return jdbc.update("delete from footprint.visit where customer_id = ? and business_id = ?", customerId, businessId) > 0;
    }

    @Override
    public void clear(UUID customerId) {
        jdbc.update("delete from footprint.visit where customer_id = ?", customerId);
    }

    @Override
    public Page<FootprintVisit> pageOf(UUID customerId, PageRequest pageRequest) {
        var visits = jdbc.query("""
            select customer_id, business_id, last_viewed_at from footprint.visit
            where customer_id = ? order by last_viewed_at desc, business_id limit ? offset ?
            """,
            (rs, rowNum) -> new FootprintVisit(
                rs.getObject("customer_id", UUID.class), rs.getObject("business_id", UUID.class),
                rs.getTimestamp("last_viewed_at").toInstant()),
            customerId, pageRequest.size(), pageRequest.offset());
        return new Page<>(visits, pageRequest.page(), pageRequest.size(), countOf(customerId));
    }

    private long countOf(UUID customerId) {
        var total = jdbc.queryForObject("select count(*) from footprint.visit where customer_id = ?", Long.class, customerId);
        return total == null ? 0 : total;
    }
}
