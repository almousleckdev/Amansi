package com.amansi.vendormanagement.infrastructure;

import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.IdDocumentType;
import com.amansi.vendormanagement.domain.OwnerIdentity;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.Optional;
import java.util.UUID;

@Repository
class VendorStaffAccountAuthRepositoryImpl implements VendorStaffAccountAuthRepository {

    private static final RowMapper<VendorStaffAccount> ROW_MAPPER = (rs, rowNum) -> VendorStaffAccount.reconstitute(
        (UUID) rs.getObject("id"),
        rs.getObject("business_id") != null ? TenantId.of((UUID) rs.getObject("business_id")) : null,
        PhoneNumber.of(rs.getString("phone_number")),
        rs.getString("password_hash"),
        VendorStaffRole.valueOf(rs.getString("role")),
        LocationScopeCodec.decode(rs.getString("location_scope_type"), rs.getString("location_scope_ids")),
        rs.getString("owner_full_name") != null
            ? new OwnerIdentity(
                rs.getString("owner_full_name"),
                IdDocumentType.valueOf(rs.getString("owner_id_document_type")),
                rs.getString("owner_id_front_url"),
                rs.getString("owner_id_back_url"))
            : null,
        rs.getBoolean("active"),
        rs.getBoolean("must_change_password"),
        rs.getBoolean("removed"),
        rs.getTimestamp("created_at").toInstant());

    private final JdbcTemplate adminJdbcTemplate;

    VendorStaffAccountAuthRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbcTemplate) {
        this.adminJdbcTemplate = adminJdbcTemplate;
    }

    @Override
    public Optional<VendorStaffAccount> findById(UUID id) {
        return adminJdbcTemplate.query(
                "select * from vendormanagement.vendor_staff_account where id = ?", ROW_MAPPER, id)
            .stream().findFirst();
    }

    @Override
    public Optional<VendorStaffAccount> findByIdForUpdate(UUID id) {
        return adminJdbcTemplate.query(
                "select * from vendormanagement.vendor_staff_account where id = ? for update", ROW_MAPPER, id)
            .stream().findFirst();
    }

    @Override
    public Optional<VendorStaffAccount> findByPhoneNumber(PhoneNumber phoneNumber) {
        return adminJdbcTemplate.query(
                "select * from vendormanagement.vendor_staff_account where phone_number = ? and not removed",
                ROW_MAPPER, phoneNumber.value())
            .stream().findFirst();
    }

    @Override
    public void save(VendorStaffAccount account) {
        var ownerIdentity = account.ownerIdentity();
        adminJdbcTemplate.update(
            """
            insert into vendormanagement.vendor_staff_account
                (id, business_id, phone_number, password_hash, role, location_scope_type, location_scope_ids,
                 owner_full_name, owner_id_document_type, owner_id_front_url, owner_id_back_url, created_at, active, must_change_password, removed)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (id) do update set
                business_id = excluded.business_id,
                password_hash = excluded.password_hash,
                role = excluded.role,
                location_scope_type = excluded.location_scope_type,
                location_scope_ids = excluded.location_scope_ids,
                owner_full_name = excluded.owner_full_name,
                owner_id_document_type = excluded.owner_id_document_type,
                owner_id_front_url = excluded.owner_id_front_url,
                owner_id_back_url = excluded.owner_id_back_url,
                active = excluded.active,
                must_change_password = excluded.must_change_password,
                removed = excluded.removed
            """,
            ps -> {
                ps.setObject(1, account.id());
                setNullableUuid(ps, 2, account.businessId() != null ? account.businessId().value() : null);
                ps.setString(3, account.phoneNumber().value());
                ps.setString(4, account.passwordHash());
                ps.setString(5, account.role().name());
                ps.setString(6, LocationScopeCodec.typeOf(account.locationScope()));
                ps.setString(7, LocationScopeCodec.idsOf(account.locationScope()));
                ps.setString(8, ownerIdentity != null ? ownerIdentity.fullName() : null);
                ps.setString(9, ownerIdentity != null ? ownerIdentity.idDocumentType().name() : null);
                ps.setString(10, ownerIdentity != null ? ownerIdentity.idFrontUrl() : null);
                ps.setString(11, ownerIdentity != null ? ownerIdentity.idBackUrl() : null);
                ps.setTimestamp(12, Timestamp.from(account.createdAt()));
                ps.setBoolean(13, account.isActive());
                ps.setBoolean(14, account.mustChangePassword());
                ps.setBoolean(15, account.isRemoved());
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
