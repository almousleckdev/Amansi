package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.PromotionPreview;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record PromotionPreviewResponse(@Nullable DishExampleResponse example, List<String> recentlyRaisedDishes) {

    static PromotionPreviewResponse from(PromotionPreview preview) {
        var example = preview.example();
        return new PromotionPreviewResponse(example == null ? null : DishExampleResponse.from(example), preview.recentlyRaisedDishes());
    }
}
