package com.amansi.vendormanagement.infrastructure;

import com.amansi.vendormanagement.domain.Location;
import com.amansi.vendormanagement.domain.TableServiceRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class TableServiceRepositoryImpl implements TableServiceRepository {

    private final JdbcTemplate jdbc;

    TableServiceRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean isOrderingEnabled(UUID locationId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select not exists (select 1 from vendormanagement.table_service where location_id = ? and not ordering_enabled)",
            Boolean.class, locationId));
    }

    @Override
    public void setOrderingEnabled(Location location, boolean enabled) {
        jdbc.update("""
            insert into vendormanagement.table_service (location_id, business_id, ordering_enabled)
            values (?, ?, ?)
            on conflict (location_id) do update set ordering_enabled = excluded.ordering_enabled
            """, location.id(), location.businessId().value(), enabled);
    }
}
