package com.amansi.cartordering.application;

import com.amansi.sharedkernel.Money;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record OptionView(UUID id, @Nullable String name, @Nullable Money priceDelta) {
}
