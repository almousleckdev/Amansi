package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.deliverydispatch.domain.DriverFix;
import com.amansi.deliverydispatch.domain.NearbyDriver;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.SharedContainers;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.data.redis.core.StringRedisTemplate;

import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Random;
import java.util.UUID;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.stream.IntStream;

import static com.amansi.testsupport.DispatchScenario.FAR_AWAY;
import static com.amansi.testsupport.DispatchScenario.ONE_KM_AWAY;
import static com.amansi.testsupport.DispatchScenario.RESTAURANT;
import static com.amansi.testsupport.DispatchScenario.THREE_KM_AWAY;
import static com.amansi.testsupport.DispatchScenario.TWO_KM_AWAY;
import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class RedisDriverLocationStoreIntegrationTests extends PostgresRedisIntegrationTest {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");

    @Autowired
    StringRedisTemplate redis;

    @BeforeEach
    void flush() {
        SharedContainers.flushRedis();
    }

    private static DriverFix fixAt(GeoPoint point, Instant recordedAt) {
        return new DriverFix(point, 10, recordedAt, null, null, false);
    }

    private RedisDriverLocationStore storeWithHeartbeat(Duration heartbeat) {
        return new RedisDriverLocationStore(redis, new DispatchPolicy(
            10_000, Duration.ofSeconds(30), 3, Duration.ofMinutes(10), heartbeat, 5, 20, 200));
    }

    @Test
    void aReportedPositionCanBeReadBack() {
        var store = storeWithHeartbeat(Duration.ofSeconds(90));
        var driver = UUID.randomUUID();

        store.report(driver, fixAt(ONE_KM_AWAY, NOW));

        var position = store.positionOf(driver).orElseThrow();
        assertThat(position.point().latitude()).isEqualTo(ONE_KM_AWAY.latitude());
        assertThat(position.point().longitude()).isEqualTo(ONE_KM_AWAY.longitude());
        assertThat(position.reportedAt()).isEqualTo(NOW);
        assertThat(store.positionOf(UUID.randomUUID())).isEmpty();
    }

    @Test
    void aNewReportReplacesTheOldPosition() {
        var store = storeWithHeartbeat(Duration.ofSeconds(90));
        var driver = UUID.randomUUID();

        store.report(driver, fixAt(ONE_KM_AWAY, NOW));
        store.report(driver, fixAt(TWO_KM_AWAY, NOW.plusSeconds(10)));

        assertThat(store.positionOf(driver).orElseThrow().point().latitude()).isEqualTo(TWO_KM_AWAY.latitude());
        assertThat(store.nearest(RESTAURANT, 10_000, 10)).hasSize(1);
    }

    @Test
    void nearestReturnsDriversWithinTheRadiusClosestFirstWithTheirDistance() {
        var store = storeWithHeartbeat(Duration.ofSeconds(90));
        var near = UUID.randomUUID();
        var mid = UUID.randomUUID();
        var far = UUID.randomUUID();
        var outside = UUID.randomUUID();
        store.report(far, fixAt(THREE_KM_AWAY, NOW));
        store.report(near, fixAt(ONE_KM_AWAY, NOW));
        store.report(mid, fixAt(TWO_KM_AWAY, NOW));
        store.report(outside, fixAt(FAR_AWAY, NOW));

        var found = store.nearest(RESTAURANT, 10_000, 10);

        assertThat(found).extracting(NearbyDriver::driverId).containsExactly(near, mid, far);
        assertThat(found.getFirst().distanceMeters()).isBetween(950L, 1050L);
        assertThat(store.nearest(RESTAURANT, 2_500, 10)).extracting(NearbyDriver::driverId).containsExactly(near, mid);
        assertThat(store.nearest(RESTAURANT, 10_000, 2)).extracting(NearbyDriver::driverId).containsExactly(near, mid);
    }

    @Test
    void aDriverWhoStopsReportingDisappearsAfterTheHeartbeatTimeout() throws InterruptedException {
        var store = storeWithHeartbeat(Duration.ofSeconds(1));
        var silent = UUID.randomUUID();
        var active = UUID.randomUUID();
        store.report(silent, fixAt(ONE_KM_AWAY, NOW));
        store.report(active, fixAt(TWO_KM_AWAY, NOW));

        Thread.sleep(1200);
        store.report(active, fixAt(TWO_KM_AWAY, NOW.plusSeconds(2)));

        assertThat(store.positionOf(silent)).isEmpty();
        assertThat(store.nearest(RESTAURANT, 10_000, 10)).extracting(NearbyDriver::driverId).containsExactly(active);
        assertThat(store.nearest(GeoPoint.of(12.6482, -8.0029), 500, 10)).isEmpty();
    }

    @Test
    void forgettingADriverRemovesThemEverywhere() {
        var store = storeWithHeartbeat(Duration.ofSeconds(90));
        var driver = UUID.randomUUID();
        store.report(driver, fixAt(ONE_KM_AWAY, NOW));

        store.forget(driver);

        assertThat(store.positionOf(driver)).isEmpty();
        assertThat(store.nearest(RESTAURANT, 10_000, 10)).isEmpty();
    }

    @Test
    void anOlderFixNeverReplacesANewerOne() {
        var store = storeWithHeartbeat(Duration.ofSeconds(90));
        var driver = UUID.randomUUID();
        store.report(driver, fixAt(TWO_KM_AWAY, NOW.plusSeconds(10)));

        var accepted = store.report(driver, fixAt(ONE_KM_AWAY, NOW));

        assertThat(accepted).isFalse();
        var position = store.positionOf(driver).orElseThrow();
        assertThat(position.point().latitude()).isEqualTo(TWO_KM_AWAY.latitude());
        assertThat(position.reportedAt()).isEqualTo(NOW.plusSeconds(10));
    }

    @Test
    void aFixWithTheSameTimeIsIgnored() {
        var store = storeWithHeartbeat(Duration.ofSeconds(90));
        var driver = UUID.randomUUID();
        store.report(driver, fixAt(ONE_KM_AWAY, NOW));

        assertThat(store.report(driver, fixAt(TWO_KM_AWAY, NOW))).isFalse();
        assertThat(store.positionOf(driver).orElseThrow().point().latitude()).isEqualTo(ONE_KM_AWAY.latitude());
    }

    @Test
    void aFixLessThanOneSecondAfterTheLastIsIgnoredAndOneSecondIsAccepted() {
        var store = storeWithHeartbeat(Duration.ofSeconds(90));
        var driver = UUID.randomUUID();
        store.report(driver, fixAt(ONE_KM_AWAY, NOW));

        assertThat(store.report(driver, fixAt(TWO_KM_AWAY, NOW.plusMillis(999)))).isFalse();
        assertThat(store.report(driver, fixAt(TWO_KM_AWAY, NOW.plusMillis(1000)))).isTrue();
        assertThat(store.positionOf(driver).orElseThrow().point().latitude()).isEqualTo(TWO_KM_AWAY.latitude());
    }

    @Test
    void concurrentFixesLeaveTheNewestOneWithItsOwnPosition() throws Exception {
        var store = storeWithHeartbeat(Duration.ofSeconds(90));
        var driver = UUID.randomUUID();
        var count = 120;
        var order = new ArrayList<Integer>(IntStream.range(0, count).boxed().toList());
        Collections.shuffle(order, new Random(7));
        var pool = Executors.newFixedThreadPool(8);
        try {
            var futures = order.stream().map(index -> pool.submit(() -> store.report(
                driver, fixAt(GeoPoint.of(12.0 + index / 1000.0, -8.0), NOW.plusSeconds(2L * index))))).toList();
            for (var future : futures) {
                future.get(10, TimeUnit.SECONDS);
            }
        } finally {
            pool.shutdownNow();
        }

        var position = store.positionOf(driver).orElseThrow();
        assertThat(position.reportedAt()).isEqualTo(NOW.plusSeconds(2L * (count - 1)));
        assertThat(position.point().latitude()).isEqualTo(12.0 + (count - 1) / 1000.0);
        assertThat(store.nearest(GeoPoint.of(12.0 + (count - 1) / 1000.0, -8.0), 100, 10)).hasSize(1);
    }

    @Test
    void onlyTheCurrentPositionIsKeptNeverAHistory() {
        var store = storeWithHeartbeat(Duration.ofSeconds(90));
        var driver = UUID.randomUUID();
        for (var index = 0; index < 50; index++) {
            store.report(driver, fixAt(ONE_KM_AWAY, NOW.plusSeconds(2L * index)));
        }

        assertThat(redis.keys("*")).containsExactlyInAnyOrder(
            "dispatch:driver-locations", "dispatch:driver-position:" + driver);
        assertThat(redis.opsForGeo().search("dispatch:driver-locations",
            org.springframework.data.redis.domain.geo.GeoReference.fromCoordinate(ONE_KM_AWAY.longitude(), ONE_KM_AWAY.latitude()),
            new org.springframework.data.geo.Distance(1, org.springframework.data.redis.connection.RedisGeoCommands.DistanceUnit.METERS)).getContent())
            .hasSize(1);
    }

    @Test
    void theStoredPositionExpiresWithTheHeartbeatTimeout() {
        var store = storeWithHeartbeat(Duration.ofSeconds(90));
        var driver = UUID.randomUUID();
        store.report(driver, fixAt(ONE_KM_AWAY, NOW));

        var remaining = redis.getExpire("dispatch:driver-position:" + driver, TimeUnit.MILLISECONDS);

        assertThat(remaining).isBetween(1L, 90_000L);
    }
}
