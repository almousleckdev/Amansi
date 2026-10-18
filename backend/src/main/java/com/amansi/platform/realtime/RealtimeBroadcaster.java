package com.amansi.platform.realtime;

import java.util.List;

public interface RealtimeBroadcaster {

    void broadcast(List<String> destinations, String payload);
}
