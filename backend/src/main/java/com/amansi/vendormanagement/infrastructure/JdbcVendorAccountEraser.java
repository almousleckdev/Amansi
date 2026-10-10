package com.amansi.vendormanagement.infrastructure;

import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.vendormanagement.domain.ErasedVendorAccounts;
import com.amansi.vendormanagement.domain.VendorAccountEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.UUID;

@Repository
class JdbcVendorAccountEraser implements VendorAccountEraser {

    private static final String SELF_SERVICE_REASON = "Closed by the owner";

    private static final String STAFF_FILES = """
        select unnest(array[owner_id_front_url, owner_id_back_url])
        from vendormanagement.vendor_staff_account where id = any (?)
        """;

    private static final String ERASE_STAFF = """
        update vendormanagement.vendor_staff_account
        set phone_number = ?, password_hash = null, owner_full_name = null, owner_id_document_type = null,
            owner_id_front_url = null, owner_id_back_url = null, active = false, removed = true, must_change_password = false
        where id = ?
        """;

    private static final String CLOSE_BUSINESS = """
        update vendormanagement.business
        set status = 'DELETED', status_reason = ?, business_phone_number = ?, business_email = ?,
            certificate_document_url = null, logo_url = null, cover_image_url = null, description = null, updated_at = now()
        where id = ?
        """;

    private final JdbcTemplate jdbc;

    JdbcVendorAccountEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public ErasedVendorAccounts eraseStaffAccount(UUID staffAccountId) {
        return erase(List.of(staffAccountId));
    }

    @Override
    public ErasedVendorAccounts closeBusiness(UUID businessId) {
        var staffIds = jdbc.queryForList(
            "select id from vendormanagement.vendor_staff_account where business_id = ?", UUID.class, businessId);
        var erased = erase(staffIds);
        jdbc.update(
            CLOSE_BUSINESS, SELF_SERVICE_REASON, PhoneNumber.erasedFor(businessId).value(),
            Email.erasedFor(businessId).value(), businessId);
        return erased;
    }

    private ErasedVendorAccounts erase(List<UUID> staffIds) {
        var urls = new ArrayList<String>();
        if (!staffIds.isEmpty()) {
            var ids = staffIds.toArray(UUID[]::new);
            jdbc.query(con -> {
                var statement = con.prepareStatement(STAFF_FILES);
                statement.setArray(1, con.createArrayOf("uuid", ids));
                return statement;
            }, rs -> {
                urls.add(rs.getString(1));
            });
        }
        staffIds.forEach(id -> jdbc.update(ERASE_STAFF, PhoneNumber.erasedFor(id).value(), id));
        return new ErasedVendorAccounts(List.copyOf(staffIds), urls.stream().filter(Objects::nonNull).toList());
    }
}
