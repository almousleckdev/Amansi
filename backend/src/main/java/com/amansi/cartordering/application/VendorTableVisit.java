package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.CashCollection;
import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.customeridentity.application.CustomerSummary;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record VendorTableVisit(
    TableVisit visit, TableBill bill, boolean payingInApp, List<CashCollection> cash, @Nullable CustomerSummary customer,
    TableCompanyView company, List<GiftAtTable> gifts) {
}
