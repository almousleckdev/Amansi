package com.amansi.customeridentity.domain;

import java.util.List;

public record CustomerPage(List<CustomerAccount> items, long total) {
}
