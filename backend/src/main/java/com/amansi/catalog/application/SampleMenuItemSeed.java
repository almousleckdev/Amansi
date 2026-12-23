package com.amansi.catalog.application;

import java.util.List;

record SampleMenuItemSeed(
        String name,
        String description,
        long priceMinorUnits,
        String productCategoryName,
        List<String> imageUrls,
        List<SampleSizeOption> sizeOptions) {
}
