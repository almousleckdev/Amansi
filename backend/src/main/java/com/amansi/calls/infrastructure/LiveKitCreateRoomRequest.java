package com.amansi.calls.infrastructure;

import com.fasterxml.jackson.annotation.JsonProperty;

record LiveKitCreateRoomRequest(
    String name,
    @JsonProperty("max_participants") int maxParticipants,
    @JsonProperty("empty_timeout") long emptyTimeout,
    @JsonProperty("departure_timeout") long departureTimeout) {
}
