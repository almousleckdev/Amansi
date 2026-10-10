package com.amansi.driveridentity.infrastructure;

import com.amansi.driveridentity.domain.DocumentType;
import com.amansi.driveridentity.domain.DriverDocumentExpiryRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Date;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.util.EnumMap;
import java.util.Map;
import java.util.UUID;

@Repository
class JdbcDriverDocumentExpiryRepository implements DriverDocumentExpiryRepository {

    private final JdbcTemplate jdbc;

    JdbcDriverDocumentExpiryRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Map<DocumentType, LocalDate> expiriesOf(UUID driverId) {
        var expiries = new EnumMap<DocumentType, LocalDate>(DocumentType.class);
        jdbc.query(
            "select document_type, expires_on from driveridentity.driver_document_expiry where driver_id = ?",
            rs -> {
                expiries.put(DocumentType.valueOf(rs.getString("document_type")), rs.getDate("expires_on").toLocalDate());
            },
            driverId);
        return expiries;
    }

    @Override
    public void save(UUID driverId, DocumentType type, LocalDate expiresOn, Instant now) {
        jdbc.update(
            """
            insert into driveridentity.driver_document_expiry (driver_id, document_type, expires_on, updated_at)
            values (?, ?, ?, ?)
            on conflict (driver_id, document_type) do update set expires_on = excluded.expires_on, updated_at = excluded.updated_at
            """,
            driverId, type.name(), Date.valueOf(expiresOn), Timestamp.from(now));
    }
}
