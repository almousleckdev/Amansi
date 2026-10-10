package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.Tip;
import com.amansi.paymentscommission.domain.TipSystemRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcTipSystemRepository implements TipSystemRepository {

    private final JdbcTemplate jdbc;

    JdbcTipSystemRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Optional<Tip> findByProviderReferenceForUpdate(String reference) {
        return jdbc.query(
            "select " + TipRows.COLUMNS + " from paymentscommission.tip where provider_reference = ? for update",
            TipRows.MAPPER, reference).stream().findFirst();
    }

    @Override
    public Optional<Tip> findByIdForUpdate(UUID id) {
        return jdbc.query(
            "select " + TipRows.COLUMNS + " from paymentscommission.tip where id = ? for update",
            TipRows.MAPPER, id).stream().findFirst();
    }

    @Override
    public void save(Tip tip) {
        jdbc.update("""
            update paymentscommission.tip set status = ?, captured_at = ?, updated_at = ? where id = ?
            """,
            tip.status().name(), tip.capturedAt() == null ? null : Timestamp.from(tip.capturedAt()),
            Timestamp.from(tip.updatedAt()), tip.id());
    }

    @Override
    public List<Tip> findPendingCreatedBefore(Instant createdBefore, int limit) {
        return jdbc.query(
            "select " + TipRows.COLUMNS + """
                from paymentscommission.tip where status = 'PENDING' and created_at < ?
                order by created_at limit ?
                """,
            TipRows.MAPPER, Timestamp.from(createdBefore), limit);
    }
}
