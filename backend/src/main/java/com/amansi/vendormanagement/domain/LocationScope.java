package com.amansi.vendormanagement.domain;

public sealed interface LocationScope permits AllLocations, SpecificLocations {
}
