package com.amansi.driveridentity.infrastructure;

import com.amansi.driveridentity.domain.DriverPersonalDataEraser;
import com.amansi.platform.storage.StoredFileRemover;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Objects;
import java.util.UUID;

@Repository
class JdbcDriverPersonalDataEraser implements DriverPersonalDataEraser {

    private static final String DOCUMENT_URLS = """
        select unnest(array[profile_photo_url, national_id_front_url, national_id_back_url, driving_license_front_url,
            driving_license_back_url, vehicle_registration_url, commercial_permit_url, insurance_url,
            health_certificate_url])
        from driveridentity.driver_profile where driver_account_id = ?
        """;

    private final JdbcTemplate jdbc;
    private final StoredFileRemover fileRemover;

    JdbcDriverPersonalDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc, StoredFileRemover fileRemover) {
        this.jdbc = jdbc;
        this.fileRemover = fileRemover;
    }

    @Override
    public void eraseFor(UUID driverId) {
        jdbc.queryForList(DOCUMENT_URLS, String.class, driverId).stream()
            .filter(Objects::nonNull)
            .forEach(fileRemover::remove);
        jdbc.update("delete from driveridentity.driver_profile where driver_account_id = ?", driverId);
        jdbc.update("delete from driveridentity.driver_support_request where driver_id = ?", driverId);
        jdbc.update("delete from driveridentity.driver_document_expiry where driver_id = ?", driverId);
    }
}
