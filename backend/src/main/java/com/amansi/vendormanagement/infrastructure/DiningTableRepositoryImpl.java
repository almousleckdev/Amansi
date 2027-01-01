package com.amansi.vendormanagement.infrastructure;

import com.amansi.vendormanagement.domain.DiningTable;
import com.amansi.vendormanagement.domain.DiningTableRepository;
import com.amansi.vendormanagement.domain.TableCode;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Repository
class DiningTableRepositoryImpl implements DiningTableRepository {

    private static final String SELECT = """
        select id, business_id, location_id, number, seats, area, active, code
        from vendormanagement.dining_table
        """;

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    DiningTableRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public List<DiningTable> findByLocation(UUID locationId) {
        return findByLocations(List.of(locationId));
    }

    @Override
    public List<DiningTable> findByLocations(Collection<UUID> locationIds) {
        return locationIds.isEmpty()
            ? List.of()
            : named.query(
                SELECT + " where location_id in (:ids) order by active desc, number, id", Map.of("ids", locationIds),
                DiningTableRepositoryImpl::mapRow);
    }

    @Override
    public List<DiningTable> findAll(Collection<UUID> ids) {
        return ids.isEmpty()
            ? List.of()
            : named.query(SELECT + " where id in (:ids) order by number", Map.of("ids", ids), DiningTableRepositoryImpl::mapRow);
    }

    @Override
    public Optional<DiningTable> findById(UUID locationId, UUID tableId) {
        return jdbc.query(
                SELECT + " where id = ? and location_id = ?", DiningTableRepositoryImpl::mapRow, tableId, locationId)
            .stream().findFirst();
    }

    @Override
    public Optional<DiningTable> findInUseByCode(TableCode code) {
        return jdbc.query(SELECT + " where code = ? and active", DiningTableRepositoryImpl::mapRow, code.value())
            .stream().findFirst();
    }

    @Override
    public void insert(List<DiningTable> tables) {
        jdbc.batchUpdate(
            """
            insert into vendormanagement.dining_table (id, business_id, location_id, number, seats, area, active, code)
            values (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            tables.stream().map(table -> new Object[] {
                table.id(), table.businessId(), table.locationId(), table.number(), table.seats(), table.area(),
                table.active(), table.code().value()}).toList());
    }

    @Override
    public void update(DiningTable table) {
        jdbc.update(
            "update vendormanagement.dining_table set number = ?, seats = ?, area = ?, active = ?, code = ? where id = ?",
            table.number(), table.seats(), table.area(), table.active(), table.code().value(),
            table.id());
    }

    private static DiningTable mapRow(ResultSet rs, int row) throws SQLException {
        return new DiningTable(
            rs.getObject("id", UUID.class), rs.getObject("business_id", UUID.class), rs.getObject("location_id", UUID.class),
            rs.getInt("number"), rs.getInt("seats"), rs.getString("area"), rs.getBoolean("active"),
            new TableCode(rs.getString("code")));
    }
}
