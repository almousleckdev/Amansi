package com.amansi.chat.domain;

import java.util.Collection;
import java.util.Map;

public interface PartyDirectory {
    Map<Party, PartyProfile> profilesOf(Collection<Party> parties);
}
