package com.amansi.deliverydispatch.infrastructure;

import com.amansi.sharedkernel.GeoPoint;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class EncodedPolylineTests {

    @Test
    void decodesTheDocumentedGoogleExample() {
        var points = EncodedPolyline.decode("_p~iF~ps|U_ulLnnqC_mqNvxq`@");

        assertThat(points).containsExactly(
            GeoPoint.of(38.5, -120.2), GeoPoint.of(40.7, -120.95), GeoPoint.of(43.252, -126.453));
    }

    @Test
    void anEmptyStringHasNoPoints() {
        assertThat(EncodedPolyline.decode("")).isEmpty();
    }
}
