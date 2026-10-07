package com.amansi.sharedkernel;

import java.util.List;
import java.util.UUID;

public record OptionGroupSpec(UUID id, boolean required, int minSelections, int maxSelections, List<OptionSpec> options) {

    public OptionGroupSpec {
        options = List.copyOf(options);
    }
}
