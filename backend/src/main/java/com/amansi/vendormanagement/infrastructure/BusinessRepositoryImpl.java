package com.amansi.vendormanagement.infrastructure;

import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.BusinessVertical;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class BusinessRepositoryImpl implements BusinessRepository {

    private static final RowMapper<Business> ROW_MAPPER = (rs, rowNum) -> Business.reconstitute(
        TenantId.of((UUID) rs.getObject("id")),
        rs.getString("legal_name"),
        rs.getString("display_name"),
        PhoneNumber.of(rs.getString("business_phone_number")),
        Email.of(rs.getString("business_email")),
        BusinessStatus.valueOf(rs.getString("status")),
        BusinessVertical.valueOf(rs.getString("vertical")),
        rs.getString("certificate_document_url"),
        (UUID) rs.getObject("owner_staff_account_id"),
        rs.getTimestamp("created_at").toInstant(),
        rs.getTimestamp("updated_at").toInstant());

    private final JdbcTemplate adminJdbcTemplate;

    BusinessRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbcTemplate) {
        this.adminJdbcTemplate = adminJdbcTemplate;
    }

    @Override
    public Optional<Business> findById(TenantId id) {
        var results = adminJdbcTemplate.query(
            "select * from vendormanagement.business where id = ?", ROW_MAPPER, id.value());
        return results.stream().findFirst();
    }

    @Override
    public List<Business> findAll() {
        return adminJdbcTemplate.query("select * from vendormanagement.business", ROW_MAPPER);
    }

    @Override
    public void save(Business business) {
        adminJdbcTemplate.update(
            """
            insert into vendormanagement.business
                (id, legal_name, display_name, business_phone_number, business_email, status, vertical,
                 certificate_document_url, owner_staff_account_id, created_at, updated_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (id) do update set
                legal_name = excluded.legal_name,
                display_name = excluded.display_name,
                status = excluded.status,
                certificate_document_url = excluded.certificate_document_url,
                owner_staff_account_id = excluded.owner_staff_account_id,
                updated_at = excluded.updated_at
            """,
            ps -> {
                ps.setObject(1, business.id().value());
                ps.setString(2, business.legalName());
                ps.setString(3, business.displayName());
                ps.setString(4, business.businessPhoneNumber().value());
                ps.setString(5, business.businessEmail().value());
                ps.setString(6, business.status().name());
                ps.setString(7, business.vertical().name());
                ps.setString(8, business.certificateDocumentUrl());
                setNullableUuid(ps, 9, business.ownerStaffAccountId());
                ps.setTimestamp(10, Timestamp.from(business.createdAt()));
                ps.setTimestamp(11, Timestamp.from(business.updatedAt()));
            });
    }

    private void setNullableUuid(PreparedStatement ps, int index, @Nullable UUID value) throws SQLException {
        if (value == null) {
            ps.setNull(index, Types.OTHER);
        } else {
            ps.setObject(index, value);
        }
    }
}
