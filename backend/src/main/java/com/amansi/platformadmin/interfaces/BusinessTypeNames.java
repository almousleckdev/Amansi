package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.Category;

import java.util.Comparator;
import java.util.List;

final class BusinessTypeNames {

    private BusinessTypeNames() {
    }

    static List<String> of(Category category) {
        return category.businessTypes().stream().map(Enum::name).sorted(Comparator.naturalOrder()).toList();
    }
}
