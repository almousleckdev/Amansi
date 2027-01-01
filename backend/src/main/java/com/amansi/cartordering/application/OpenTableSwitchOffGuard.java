package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableVisitRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.vendormanagement.application.DiningTableSwitchOffRequested;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

import java.util.Map;

@Component
class OpenTableSwitchOffGuard {

    private final TableVisitRepository visits;

    OpenTableSwitchOffGuard(TableVisitRepository visits) {
        this.visits = visits;
    }

    @EventListener
    void on(DiningTableSwitchOffRequested event) {
        if (visits.isOpenAtTable(event.tableId())) {
            throw new ConflictException("customers are at this table", "TABLE_IN_USE", Map.of());
        }
    }
}
