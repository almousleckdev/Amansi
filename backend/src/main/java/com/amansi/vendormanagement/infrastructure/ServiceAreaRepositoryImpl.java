package com.amansi.vendormanagement.infrastructure;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.domain.LocationStatus;
import com.amansi.vendormanagement.domain.ServiceAreaFilter;
import com.amansi.vendormanagement.domain.ServiceAreaRepository;
import com.amansi.vendormanagement.domain.ServiceAreaView;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class ServiceAreaRepositoryImpl implements ServiceAreaRepository {

    private static final String FROM = """
        from vendormanagement.location l
        join vendormanagement.business b on b.id = l.business_id
        where b.status <> 'DELETED'
        """;

    private final NamedParameterJdbcTemplate jdbc;

    ServiceAreaRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(adminJdbc);
    }

    @Override
    public Page<ServiceAreaView> search(ServiceAreaFilter filter, PageRequest pageRequest) {
        var conditions = new StringBuilder();
        var parameters = new MapSqlParameterSource()
            .addValue("limit", pageRequest.size()).addValue("offset", pageRequest.offset());
        if (filter.status() != null) {
            conditions.append(" and l.status = :status");
            parameters.addValue("status", filter.status().name());
        }
        if (filter.minRadiusMeters() != null) {
            conditions.append(" and l.delivery_radius_meters >= :minRadius");
            parameters.addValue("minRadius", filter.minRadiusMeters());
        }
        if (filter.search() != null && !filter.search().isBlank()) {
            conditions.append("""
                 and (b.display_name ilike :text escape '\\' or l.name ilike :text escape '\\'
                      or l.city ilike :text escape '\\' or l.province ilike :text escape '\\')
                """);
            parameters.addValue("text", "%" + escapeLike(filter.search().trim()) + "%");
        }
        var items = jdbc.query("""
            select l.id, l.business_id, b.display_name as business_name, l.name, l.city, l.province, l.address,
                   l.status, l.delivery_radius_meters
            """ + FROM + conditions + " order by b.display_name, l.name, l.id limit :limit offset :offset",
            parameters,
            (rs, rowNum) -> new ServiceAreaView(
                (UUID) rs.getObject("id"), (UUID) rs.getObject("business_id"), rs.getString("business_name"),
                rs.getString("name"), rs.getString("city"), rs.getString("province"), rs.getString("address"),
                LocationStatus.valueOf(rs.getString("status")), rs.getInt("delivery_radius_meters")));
        var total = jdbc.queryForObject("select count(*) " + FROM + conditions, parameters, Long.class);
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    private static String escapeLike(String text) {
        return text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }
}
