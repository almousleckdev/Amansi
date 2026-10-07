package com.amansi.promotions.infrastructure;

import com.amansi.promotions.domain.LocationOwnership;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcLocationOwnership implements LocationOwnership {

    private final NamedParameterJdbcTemplate jdbc;

    JdbcLocationOwnership(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(adminJdbc);
    }

    @Override
    public boolean allBelongTo(UUID businessId, Collection<UUID> locationIds) {
        if (locationIds.isEmpty()) {
            return true;
        }
        var count = jdbc.queryForObject(
            "select count(*) from vendormanagement.location where business_id = :business and id in (:ids)",
            new MapSqlParameterSource().addValue("business", businessId).addValue("ids", locationIds), Long.class);
        return count != null && count == locationIds.stream().distinct().count();
    }

    @Override
    public java.util.Map<UUID, UUID> businessesOf(Collection<UUID> locationIds) {
        var found = new java.util.HashMap<UUID, UUID>();
        if (locationIds.isEmpty()) {
            return found;
        }
        jdbc.query("select id, business_id from vendormanagement.location where id in (:ids)",
            new MapSqlParameterSource("ids", locationIds),
            rs -> {
                found.put((UUID) rs.getObject("id"), (UUID) rs.getObject("business_id"));
            });
        return found;
    }

    @Override
    public Optional<UUID> businessOf(UUID locationId) {
        return jdbc.queryForList(
            "select business_id from vendormanagement.location where id = :id",
            new MapSqlParameterSource("id", locationId), UUID.class).stream().findFirst();
    }
}
