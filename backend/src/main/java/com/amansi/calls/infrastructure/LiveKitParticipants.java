package com.amansi.calls.infrastructure;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import org.jspecify.annotations.Nullable;

import java.util.List;

@JsonIgnoreProperties(ignoreUnknown = true)
record LiveKitParticipants(@Nullable List<LiveKitParticipant> participants) {
}
