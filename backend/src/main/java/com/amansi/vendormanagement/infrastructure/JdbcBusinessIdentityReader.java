package com.amansi.vendormanagement.infrastructure;

import com.amansi.vendormanagement.domain.BusinessIdentity;
import com.amansi.vendormanagement.domain.BusinessIdentityReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;
import java.util.UUID;

@Repository
class JdbcBusinessIdentityReader implements BusinessIdentityReader {

    private final NamedParameterJdbcTemplate jdbc;

    JdbcBusinessIdentityReader(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(adminJdbc);
    }

    @Override
    public List<BusinessIdentity> identitiesOf(Collection<UUID> businessIds) {
        return jdbc.query(
            "select id, display_name, logo_url from vendormanagement.business where id in (:ids)",
            new MapSqlParameterSource("ids", businessIds),
            (rs, rowNum) -> new BusinessIdentity(
                rs.getObject("id", UUID.class), rs.getString("display_name"), rs.getString("logo_url")));
    }
}
