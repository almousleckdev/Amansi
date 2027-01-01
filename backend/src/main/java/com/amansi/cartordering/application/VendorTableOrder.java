package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableOrder;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.customeridentity.application.CustomerSummary;
import org.jspecify.annotations.Nullable;

public record VendorTableOrder(TableOrder order, TableVisit visit, @Nullable CustomerSummary customer) {
}
