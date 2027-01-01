package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.PlacedTableOrder;
import com.amansi.cartordering.domain.TableOrderSystemRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class TableVisitQuery {

    private final TableOrderSystemRepository system;

    public TableVisitQuery(TableOrderSystemRepository system) {
        this.system = system;
    }

    public Optional<UUID> visitOf(UUID orderId) {
        return system.find(orderId).map(PlacedTableOrder::visitId);
    }
}
