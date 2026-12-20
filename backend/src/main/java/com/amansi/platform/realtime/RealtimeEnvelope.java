package com.amansi.platform.realtime;

import java.util.List;

record RealtimeEnvelope(List<String> destinations, String payload) {
}
