package com.amansi.calls.application;

import com.amansi.calls.domain.JoinKey;
import org.jspecify.annotations.Nullable;

public record AcceptedCall(CallView view, @Nullable JoinKey joinKey) {
}
