package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.DispatchPolicy;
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
import java.util.UUID;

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

    private RedisDriverLocationStore storeWithHeartbeat(Duration heartbeat) {
        return new RedisDriverLocationStore(redis, new DispatchPolicy(
            10_000, Duration.ofSeconds(30), 3, Duration.ofMinutes(10), heartbeat, 5, 20, 200));
    }

    @Test
    void aReportedPositionCanBeReadBack() {
        var store = storeWithHeartbeat(Duration.ofSeconds(90));
        var driver = UUID.randomUUID();

        store.report(driver, ONE_KM_AWAY, NOW);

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

        store.report(driver, ONE_KM_AWAY, NOW);
        store.report(driver, TWO_KM_AWAY, NOW.plusSeconds(10));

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
        store.report(far, THREE_KM_AWAY, NOW);
        store.report(near, ONE_KM_AWAY, NOW);
        store.report(mid, TWO_KM_AWAY, NOW);
        store.report(outside, FAR_AWAY, NOW);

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
        store.report(silent, ONE_KM_AWAY, NOW);
        store.report(active, TWO_KM_AWAY, NOW);

        Thread.sleep(1200);
        store.report(active, TWO_KM_AWAY, NOW.plusSeconds(2));

        assertThat(store.positionOf(silent)).isEmpty();
        assertThat(store.nearest(RESTAURANT, 10_000, 10)).extracting(NearbyDriver::driverId).containsExactly(active);
        assertThat(store.nearest(GeoPoint.of(12.6482, -8.0029), 500, 10)).isEmpty();
    }

    @Test
    void forgettingADriverRemovesThemEverywhere() {
        var store = storeWithHeartbeat(Duration.ofSeconds(90));
        var driver = UUID.randomUUID();
        store.report(driver, ONE_KM_AWAY, NOW);

        store.forget(driver);

        assertThat(store.positionOf(driver)).isEmpty();
        assertThat(store.nearest(RESTAURANT, 10_000, 10)).isEmpty();
    }
}
