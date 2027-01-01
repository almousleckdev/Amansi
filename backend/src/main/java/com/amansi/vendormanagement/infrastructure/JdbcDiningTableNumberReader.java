package com.amansi.vendormanagement.infrastructure;

import com.amansi.vendormanagement.domain.DiningTableNumberReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;
import java.util.UUID;

@Repository
class JdbcDiningTableNumberReader implements DiningTableNumberReader {

    private static final String SELECT =
        "select number from vendormanagement.dining_table where id = any(?) order by number";

    private final JdbcTemplate jdbc;

    JdbcDiningTableNumberReader(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public List<Integer> numbersOf(Collection<UUID> tableIds) {
        return tableIds.isEmpty()
            ? List.of()
            : jdbc.queryForList(SELECT, Integer.class, (Object) tableIds.toArray(UUID[]::new));
    }
}
