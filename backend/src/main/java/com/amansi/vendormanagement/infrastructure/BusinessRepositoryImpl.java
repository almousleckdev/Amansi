package com.amansi.vendormanagement.infrastructure;

import java.sql.ResultSet;
import java.time.Instant;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.BusinessStatus;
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
        BusinessType.valueOf(rs.getString("business_type")),
        rs.getString("certificate_document_url"),
        rs.getString("logo_url"),
        rs.getString("cover_image_url"),
        rs.getString("description"),
        (UUID) rs.getObject("owner_staff_account_id"),
        rs.getString("rejection_reason"),
        rs.getString("status_reason"),
        rs.getBoolean("resubmission_allowed"),
        rs.getInt("resubmission_count"),
        rs.getTimestamp("created_at").toInstant(),
        rs.getTimestamp("updated_at").toInstant(),
        instantOrNull(rs, "approved_at"));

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
                (id, legal_name, display_name, business_phone_number, business_email, status, business_type,
                 certificate_document_url, logo_url, owner_staff_account_id, rejection_reason, created_at, updated_at,
                 description, status_reason, cover_image_url, resubmission_allowed, resubmission_count, approved_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (id) do update set
                business_type = excluded.business_type,
                legal_name = excluded.legal_name,
                display_name = excluded.display_name,
                business_phone_number = excluded.business_phone_number,
                business_email = excluded.business_email,
                description = excluded.description,
                status = excluded.status,
                certificate_document_url = excluded.certificate_document_url,
                logo_url = excluded.logo_url,
                cover_image_url = excluded.cover_image_url,
                owner_staff_account_id = excluded.owner_staff_account_id,
                rejection_reason = excluded.rejection_reason,
                status_reason = excluded.status_reason,
                resubmission_allowed = excluded.resubmission_allowed,
                resubmission_count = excluded.resubmission_count,
                approved_at = excluded.approved_at,
                updated_at = excluded.updated_at
            """,
            ps -> {
                ps.setObject(1, business.id().value());
                ps.setString(2, business.legalName());
                ps.setString(3, business.displayName());
                ps.setString(4, business.businessPhoneNumber().value());
                ps.setString(5, business.businessEmail().value());
                ps.setString(6, business.status().name());
                ps.setString(7, business.businessType().name());
                ps.setString(8, business.certificateDocumentUrl());
                ps.setString(9, business.logoUrl());
                setNullableUuid(ps, 10, business.ownerStaffAccountId());
                ps.setString(11, business.rejectionReason());
                ps.setTimestamp(12, Timestamp.from(business.createdAt()));
                ps.setTimestamp(13, Timestamp.from(business.updatedAt()));
                ps.setString(14, business.description());
                ps.setString(15, business.statusReason());
                ps.setString(16, business.coverImageUrl());
                ps.setBoolean(17, business.resubmissionAllowed());
                ps.setInt(18, business.resubmissionCount());
                ps.setTimestamp(19, business.approvedAt() == null ? null : Timestamp.from(business.approvedAt()));
            });
    }

    @Override
    public void saveCategories(TenantId businessId, UUID primaryCategoryId, List<UUID> additionalCategoryIds) {
        adminJdbcTemplate.update("delete from vendormanagement.business_category where business_id = ?", businessId.value());
        insertCategory(businessId, primaryCategoryId, true);
        for (UUID categoryId : additionalCategoryIds) {
            insertCategory(businessId, categoryId, false);
        }
    }

    @Override
    public List<UUID> findCategoryIds(TenantId businessId) {
        return adminJdbcTemplate.query(
            "select category_id from vendormanagement.business_category where business_id = ? order by is_primary desc",
            (rs, rowNum) -> (UUID) rs.getObject("category_id"), businessId.value());
    }

    private void insertCategory(TenantId businessId, UUID categoryId, boolean primary) {
        adminJdbcTemplate.update(
            "insert into vendormanagement.business_category (business_id, category_id, is_primary) values (?, ?, ?)",
            businessId.value(), categoryId, primary);
    }

    private static @Nullable Instant instantOrNull(ResultSet rs, String column) throws SQLException {
        var value = rs.getTimestamp(column);
        return value == null ? null : value.toInstant();
    }

    private void setNullableUuid(PreparedStatement ps, int index, @Nullable UUID value) throws SQLException {
        if (value == null) {
            ps.setNull(index, Types.OTHER);
        } else {
            ps.setObject(index, value);
        }
    }
}
