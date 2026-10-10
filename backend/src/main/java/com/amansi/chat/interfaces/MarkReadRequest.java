package com.amansi.chat.interfaces;

import jakarta.validation.constraints.Min;

public record MarkReadRequest(@Min(1) long upToSequence) {
}
