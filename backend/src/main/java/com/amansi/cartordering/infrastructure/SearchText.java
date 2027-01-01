package com.amansi.cartordering.infrastructure;

final class SearchText {

    private SearchText() {
    }

    static String containing(String text) {
        return "%" + text.trim().replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%";
    }
}
