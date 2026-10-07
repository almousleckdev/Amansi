package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.PayoutOrderPage;

import java.util.List;

public record PayoutOrdersResponse(String currency, List<PayoutOrderResponse> items, int page, int size, long total) {

    public static PayoutOrdersResponse of(PayoutOrderPage page) {
        return new PayoutOrdersResponse(
            ReportCurrency.CURRENCY, page.items().stream().map(PayoutOrderResponse::of).toList(), page.page(),
            page.size(), page.total());
    }
}
