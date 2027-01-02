package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableBillPayment;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.vendormanagement.application.PublicLocation;
import org.jspecify.annotations.Nullable;

public record TableVisitView(TableVisit visit, TableBill bill, @Nullable TableBillPayment openPayment, @Nullable PublicLocation restaurant,
    TableCompanyView company) {

    TableVisitView with(TableCompanyView people) {
        return new TableVisitView(visit, bill, openPayment, restaurant, people);
    }

    TableVisitView at(@Nullable PublicLocation place) {
        return new TableVisitView(visit, bill, openPayment, place, company);
    }
}
