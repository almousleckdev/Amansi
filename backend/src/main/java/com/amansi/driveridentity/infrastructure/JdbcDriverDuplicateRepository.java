package com.amansi.driveridentity.infrastructure;

import com.amansi.driveridentity.domain.DriverDuplicateRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcDriverDuplicateRepository implements DriverDuplicateRepository {

    private static final String USED_BY_ANOTHER = """
        select exists (
            select 1
            from driveridentity.driver_profile p
            join driveridentity.driver_account a on a.id = p.driver_account_id
            where p.driver_account_id <> ?
              and (p.submitted or a.status <> 'PENDING_APPROVAL')
              and upper(regexp_replace(p.%s, '[^[:alnum:]]', '', 'g')) = upper(regexp_replace(?, '[^[:alnum:]]', '', 'g')))
        """;
    private static final String NATIONAL_ID_USED = USED_BY_ANOTHER.formatted("national_id_number");
    private static final String PLATE_USED = USED_BY_ANOTHER.formatted("vehicle_plate_number");

    private final JdbcTemplate jdbc;

    JdbcDriverDuplicateRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean nationalIdUsedByAnother(UUID accountId, String nationalIdNumber) {
        return usedByAnother(NATIONAL_ID_USED, accountId, nationalIdNumber);
    }

    @Override
    public boolean plateUsedByAnother(UUID accountId, String plateNumber) {
        return usedByAnother(PLATE_USED, accountId, plateNumber);
    }

    private boolean usedByAnother(String query, UUID accountId, String number) {
        jdbc.queryForObject(
            "select pg_advisory_xact_lock(hashtextextended('driver-application-numbers', 0))::text", String.class);
        return Boolean.TRUE.equals(jdbc.queryForObject(query, Boolean.class, accountId, number));
    }
}
