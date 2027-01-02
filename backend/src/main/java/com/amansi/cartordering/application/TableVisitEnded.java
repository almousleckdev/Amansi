package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.cartordering.domain.TableVisitOutcome;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;

@NamedInterface
public record TableVisitEnded(
    UUID visitId, UUID businessId, UUID locationId, String businessName, Instant openedAt, Instant closedAt,
    boolean leftUnpaid, Set<UUID> servedCustomers, @Nullable Map<UUID, Long> paidByCustomer) {

    public TableVisitEnded {
        paidByCustomer = paidByCustomer == null ? Map.of() : Map.copyOf(paidByCustomer);
    }

    static TableVisitEnded of(TableVisit visit, TableBill bill) {
        var closing = Objects.requireNonNull(visit.closing());
        return new TableVisitEnded(
            visit.id(), visit.businessId(), visit.locationId(), visit.businessDisplayName(), visit.openedAt(),
            closing.closedAt(), closing.outcome() == TableVisitOutcome.LEFT_UNPAID, bill.servedCustomers(),
            bill.paidByCustomer());
    }
}
