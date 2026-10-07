package com.amansi.booking.interfaces;

import com.amansi.booking.domain.BookingItem;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record BookingItemResponse(
    UUID productId, String productName, @Nullable String imageUrl, List<BookingOptionResponse> options, int quantity,
    BookingPriceResponse unitPrice, BookingPriceResponse lineTotal) {

    static BookingItemResponse from(BookingItem item) {
        return new BookingItemResponse(
            item.productId(), item.productName(), item.imageUrl(),
            item.options().stream().map(option -> new BookingOptionResponse(option.optionId(), option.name())).toList(),
            item.quantity(), BookingPriceResponse.of(item.unitPrice()), BookingPriceResponse.of(item.lineTotal()));
    }
}
