package com.amansi.vendormanagement.application;

import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.vendormanagement.domain.DiningTableRepository;
import com.amansi.vendormanagement.domain.TableCode;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

@NamedInterface
@Service
public class ScannedTableQuery {

    private final DiningTableRepository tables;

    public ScannedTableQuery(DiningTableRepository tables) {
        this.tables = tables;
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Optional<ScannedTable> find(String code) {
        return TableCode.isWellFormed(code)
            ? tables.findInUseByCode(new TableCode(code))
                .map(table -> new ScannedTable(table.locationId(), table.number(), table.seats()))
            : Optional.empty();
    }
}
