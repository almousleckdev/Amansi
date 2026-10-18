package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.deliverydispatch.domain.DriverFix;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.deliverydispatch.domain.DriverPosition;
import com.amansi.deliverydispatch.domain.LocationFixPolicy;
import com.amansi.deliverydispatch.domain.NearbyDriver;
import com.amansi.sharedkernel.GeoPoint;
import org.springframework.data.geo.Distance;
import org.springframework.data.geo.Point;
import org.springframework.data.redis.connection.RedisGeoCommands;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.script.DefaultRedisScript;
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
    private static final DefaultRedisScript<Long> REPORT_IF_NEWER = new DefaultRedisScript<>(
        """
        local current = redis.call('GET', KEYS[2])
        if current then
          local lastRecordedAt = tonumber(string.match(current, '^[^,]+,[^,]+,(%d+)'))
          if lastRecordedAt and tonumber(ARGV[5]) - lastRecordedAt < tonumber(ARGV[6]) then
            return 0
          end
        end
        redis.call('GEOADD', KEYS[1], ARGV[2], ARGV[3], ARGV[1])
        redis.call('SET', KEYS[2], ARGV[4], 'PX', ARGV[7])
        return 1
        """,
        Long.class);

    private final StringRedisTemplate redis;
    private final DispatchPolicy policy;

    RedisDriverLocationStore(StringRedisTemplate redis, DispatchPolicy policy) {
        this.redis = redis;
        this.policy = policy;
    }

    @Override
    public boolean report(UUID driverId, DriverFix fix) {
        var point = fix.point();
        var recordedAt = fix.recordedAt().toEpochMilli();
        var stored = redis.execute(
            REPORT_IF_NEWER,
            List.of(GEO_KEY, positionKey(driverId)),
            driverId.toString(),
            String.valueOf(point.longitude()),
            String.valueOf(point.latitude()),
            point.latitude() + SEPARATOR + point.longitude() + SEPARATOR + recordedAt,
            String.valueOf(recordedAt),
            String.valueOf(LocationFixPolicy.MIN_INTERVAL.toMillis()),
            String.valueOf(policy.heartbeatTimeout().toMillis()));
        return Long.valueOf(1).equals(stored);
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
