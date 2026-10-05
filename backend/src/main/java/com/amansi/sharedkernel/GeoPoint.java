package com.amansi.sharedkernel;

public record GeoPoint(double latitude, double longitude) {

    public GeoPoint {
        if (latitude < -90 || latitude > 90) {
            throw new IllegalArgumentException("latitude out of range: " + latitude);
        }
        if (longitude < -180 || longitude > 180) {
            throw new IllegalArgumentException("longitude out of range: " + longitude);
        }
    }

    private static final double EARTH_RADIUS_METERS = 6_371_000;

    public static GeoPoint of(double latitude, double longitude) {
        return new GeoPoint(latitude, longitude);
    }

    public long distanceMetersTo(GeoPoint other) {
        var fromLatitude = Math.toRadians(latitude);
        var toLatitude = Math.toRadians(other.latitude);
        var latitudeDelta = toLatitude - fromLatitude;
        var longitudeDelta = Math.toRadians(other.longitude - longitude);
        var a = Math.pow(Math.sin(latitudeDelta / 2), 2)
            + Math.cos(fromLatitude) * Math.cos(toLatitude) * Math.pow(Math.sin(longitudeDelta / 2), 2);
        return Math.round(2 * EARTH_RADIUS_METERS * Math.asin(Math.sqrt(a)));
    }
}
