package com.amansi.customeridentity.application;

import java.util.List;

public record CustomerListPage(List<CustomerAdminServiceCustomerSummary> items, long total, int page, int size) {
}
