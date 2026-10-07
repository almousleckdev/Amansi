package com.amansi.cartordering.domain;

import java.util.List;

public record PayoutOrderPage(List<PayoutOrder> items, int page, int size, long total) {
}
