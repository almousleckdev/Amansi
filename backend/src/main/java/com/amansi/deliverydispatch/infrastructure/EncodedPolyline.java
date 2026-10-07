package com.amansi.deliverydispatch.infrastructure;

import com.amansi.sharedkernel.GeoPoint;

import java.util.ArrayList;
import java.util.List;

final class EncodedPolyline {

    private static final double PRECISION = 1e5;

    private EncodedPolyline() {
    }

    static List<GeoPoint> decode(String encoded) {
        var points = new ArrayList<GeoPoint>();
        var index = 0;
        var latitude = 0;
        var longitude = 0;
        while (index < encoded.length()) {
            var latitudeStep = nextStep(encoded, index);
            index = latitudeStep.nextIndex();
            latitude += latitudeStep.delta();
            var longitudeStep = nextStep(encoded, index);
            index = longitudeStep.nextIndex();
            longitude += longitudeStep.delta();
            points.add(GeoPoint.of(latitude / PRECISION, longitude / PRECISION));
        }
        return points;
    }

    private static EncodedPolylineStep nextStep(String encoded, int start) {
        var index = start;
        var result = 0;
        var shift = 0;
        int chunk;
        do {
            chunk = encoded.charAt(index++) - 63;
            result |= (chunk & 0x1f) << shift;
            shift += 5;
        } while (chunk >= 0x20);
        var delta = (result & 1) != 0 ? ~(result >> 1) : result >> 1;
        return new EncodedPolylineStep(delta, index);
    }

}
