package com.amansi.footprint.infrastructure;

import com.amansi.footprint.domain.FootprintBusinessDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcFootprintBusinessDataEraser implements FootprintBusinessDataEraser {

    private final JdbcTemplate jdbc;

    JdbcFootprintBusinessDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID businessId) {
        jdbc.update("delete from footprint.visit where business_id = ?", businessId);
    }
}
