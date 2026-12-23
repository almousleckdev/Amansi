package com.amansi.identityinfrastructure.application;

public record OtpDailySendCeilingReached(String date, long sendCount, int ceiling) {
}
