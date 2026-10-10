package com.amansi.chat.infrastructure;

import java.util.List;

record ChatEventEnvelope(List<String> destinations, String payload) {
}
