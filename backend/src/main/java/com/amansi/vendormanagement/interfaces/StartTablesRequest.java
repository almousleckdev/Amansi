package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.FirstTables;
import jakarta.validation.constraints.NotNull;

public record StartTablesRequest(
    @NotNull Integer tablesOfTwo, @NotNull Integer tablesOfFour, @NotNull Integer tablesOfEight) {

    FirstTables toFirstTables() {
        return new FirstTables(tablesOfTwo, tablesOfFour, tablesOfEight);
    }
}
