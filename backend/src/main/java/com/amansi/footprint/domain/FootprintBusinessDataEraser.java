package com.amansi.footprint.domain;

import java.util.UUID;

public interface FootprintBusinessDataEraser {
    void eraseFor(UUID businessId);
}
