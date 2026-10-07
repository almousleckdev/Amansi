package com.amansi.platformadmin.application;

import com.amansi.platformadmin.domain.Category;

public record ManagedCategoryView(
    Category category, int depth, int childCount, int directBusinessCount, int totalBusinessCount) {
}
