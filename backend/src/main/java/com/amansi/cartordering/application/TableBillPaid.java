package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.PaidTableBill;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record TableBillPaid(UUID businessId, UUID visitId, int tableNumber) {

    static TableBillPaid of(PaidTableBill bill) {
        return new TableBillPaid(bill.businessId(), bill.visitId(), bill.tableNumber());
    }
}
