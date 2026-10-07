package com.amansi.reviews.application;

import java.time.Duration;

record SampleReview(String reviewerName, int rating, String comment, Duration age) {
}
