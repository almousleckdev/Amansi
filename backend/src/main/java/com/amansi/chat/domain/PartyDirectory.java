package com.amansi.chat.domain;

import java.util.Collection;
import java.util.Map;
import java.util.Optional;

public interface PartyDirectory {
    Map<Party, PartyProfile> profilesOf(Collection<Party> parties);

    Optional<String> phoneNumberOf(Party party);
}
