package com.amansi.storefront.interfaces;

import java.util.List;
import java.util.UUID;

public record OptionGroup(
    UUID id, String name, boolean required, int minSelections, int maxSelections, List<StorefrontMenuOptionResponse> options) {
}
