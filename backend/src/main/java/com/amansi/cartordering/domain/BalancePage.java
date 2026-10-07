package com.amansi.cartordering.domain;

import java.util.List;

public record BalancePage(List<BusinessBalance> items, int page, int size, long total, long awaitingPayoutTotal) {
}
