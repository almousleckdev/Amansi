package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.TableCompany;
import com.amansi.cartordering.domain.TableCompanySystemRepository;
import com.amansi.cartordering.domain.TableVisit;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Repository
class TableCompanySystemRepositoryImpl implements TableCompanySystemRepository {

    private final JdbcTemplate admin;

    TableCompanySystemRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate admin) {
        this.admin = admin;
    }

    @Override
    public Optional<TableVisit> openVisitAt(UUID tableId) {
        return admin.query(
            TableVisitRows.SELECT + " where table_id = ? and closed_at is null", TableVisitRows::map, tableId)
            .stream().findFirst();
    }

    @Override
    public int countPresent(UUID visitId) {
        return presentCustomers(visitId).size();
    }

    @Override
    public List<UUID> presentCustomers(UUID visitId) {
        return admin.queryForList(
            "select customer_id from cartordering.table_visit_person where visit_id = ? and left_at is null", UUID.class,
            visitId);
    }

    @Override
    public Map<UUID, TableCompany> ofVisits(Collection<UUID> visitIds, Instant now) {
        return TableCompanyRows.ofVisits(admin, visitIds, now);
    }
}
