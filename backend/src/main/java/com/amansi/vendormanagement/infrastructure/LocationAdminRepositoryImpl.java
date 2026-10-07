package com.amansi.vendormanagement.infrastructure;

import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.DaySchedule;
import com.amansi.vendormanagement.domain.Location;
import com.amansi.vendormanagement.domain.LocationAdminRepository;
import com.amansi.vendormanagement.domain.LocationStatus;
import com.amansi.vendormanagement.domain.OpeningHours;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.DayOfWeek;
import java.util.List;
import java.util.UUID;

@Repository
class LocationAdminRepositoryImpl implements LocationAdminRepository {

    private final JdbcTemplate adminJdbcTemplate;

    LocationAdminRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbcTemplate) {
        this.adminJdbcTemplate = adminJdbcTemplate;
    }

    @Override
    public List<Location> findByBusinessId(TenantId businessId) {
        return adminJdbcTemplate.query(
            "select * from vendormanagement.location where business_id = ? order by created_at",
            (rs, rowNum) -> {
                var locationId = (UUID) rs.getObject("id");
                var schedules = adminJdbcTemplate.query(
                    "select day_of_week, opens_at, closes_at from vendormanagement.location_opening_hours where location_id = ?",
                    (hoursRs, hoursRow) -> new DaySchedule(
                        DayOfWeek.valueOf(hoursRs.getString("day_of_week")),
                        hoursRs.getTime("opens_at").toLocalTime(),
                        hoursRs.getTime("closes_at").toLocalTime()),
                    locationId);
                return Location.reconstitute(
                    locationId, businessId, rs.getString("name"), rs.getString("address"), rs.getString("city"),
                    rs.getString("province"),
                    new GeoPoint(rs.getDouble("latitude"), rs.getDouble("longitude")),
                    LocationStatus.valueOf(rs.getString("status")), rs.getInt("delivery_radius_meters"),
                    new OpeningHours(schedules), rs.getInt("booking_capacity_per_slot"), rs.getTimestamp("created_at").toInstant());
            },
            businessId.value());
    }
}
