package com.amansi.cartordering.application;

import com.amansi.sharedkernel.GeoPoint;
import org.springframework.modulith.NamedInterface;

import java.util.OptionalLong;

@NamedInterface
public interface RoadDistanceQuery {

    OptionalLong metersBetween(GeoPoint from, GeoPoint to);
}
