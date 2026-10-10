package com.amansi.customeridentity.interfaces;

import org.jspecify.annotations.Nullable;

public record CustomerAccountDeletionRequest(@Nullable String password) {
}
