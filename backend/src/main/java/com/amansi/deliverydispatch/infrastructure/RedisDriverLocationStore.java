package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.deliverydispatch.domain.DriverPosition;
import com.amansi.deliverydispatch.domain.NearbyDriver;
import com.amansi.sharedkernel.GeoPoint;
import org.springframework.data.geo.Distance;
import org.springframework.data.geo.Point;
import org.springframework.data.redis.connection.RedisGeoCommands;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.domain.geo.GeoReference;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class RedisDriverLocationStore implements DriverLocationStore {

    private static final String GEO_KEY = "dispatch:driver-locations";
    private static final String POSITION_KEY_PREFIX = "dispatch:driver-position:";
    private static final String SEPARATOR = ",";

    private final StringRedisTemplate redis;
    private final DispatchPolicy policy;

    RedisDriverLocationStore(StringRedisTemplate redis, DispatchPolicy policy) {
        this.redis = redis;
        this.policy = policy;
    }

    @Override
    public void report(UUID driverId, GeoPoint point, Instant now) {
        redis.opsForGeo().add(GEO_KEY, new Point(point.longitude(), point.latitude()), driverId.toString());
        redis.opsForValue().set(
            positionKey(driverId),
            point.latitude() + SEPARATOR + point.longitude() + SEPARATOR + now.toEpochMilli(),
            policy.heartbeatTimeout());
    }

    @Override
    public Optional<DriverPosition> positionOf(UUID driverId) {
        return Optional.ofNullable(redis.opsForValue().get(positionKey(driverId))).map(RedisDriverLocationStore::parse);
    }

    @Override
    public List<NearbyDriver> nearest(GeoPoint around, double radiusMeters, int limit) {
        var found = redis.opsForGeo().search(
            GEO_KEY,
            GeoReference.fromCoordinate(around.longitude(), around.latitude()),
            new Distance(radiusMeters, RedisGeoCommands.DistanceUnit.METERS),
            RedisGeoCommands.GeoSearchCommandArgs.newGeoSearchArgs().includeDistance().sortAscending().limit(limit));
        if (found == null) {
            return List.of();
        }
        var live = found.getContent().stream()
            .map(result -> new NearbyDriver(
                UUID.fromString(result.getContent().getName()), Math.round(result.getDistance().getValue())))
            .toList();
        var stale = live.stream().filter(driver -> positionOf(driver.driverId()).isEmpty()).toList();
        if (!stale.isEmpty()) {
            redis.opsForGeo().remove(GEO_KEY, stale.stream().map(driver -> driver.driverId().toString()).toArray(String[]::new));
        }
        return live.stream().filter(driver -> !stale.contains(driver)).toList();
    }

    @Override
    public void forget(UUID driverId) {
        redis.opsForGeo().remove(GEO_KEY, driverId.toString());
        redis.delete(positionKey(driverId));
    }

    private static String positionKey(UUID driverId) {
        return POSITION_KEY_PREFIX + driverId;
    }

    private static DriverPosition parse(String value) {
        var parts = value.split(SEPARATOR);
        return new DriverPosition(
            GeoPoint.of(Double.parseDouble(parts[0]), Double.parseDouble(parts[1])),
            Instant.ofEpochMilli(Long.parseLong(parts[2])));
    }
}
