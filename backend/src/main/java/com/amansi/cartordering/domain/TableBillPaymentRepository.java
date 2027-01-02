package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface TableBillPaymentRepository {

    void insert(TableBillPayment payment);

    Optional<TableBillPayment> openOf(UUID visitId);

    List<TableBillPayment> openOfVisits(Collection<UUID> visitIds);

    Optional<PayableTableBill> findPayable(UUID customerId, UUID billId);

    void cancelOpenOf(UUID visitId, Instant now);
}
