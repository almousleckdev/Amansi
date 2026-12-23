package com.amansi.catalog.application;

import com.amansi.vendormanagement.application.SampleBusinessSeed;

import java.util.List;

record SampleRestaurantSeed(SampleBusinessSeed business, List<SampleMenuGroupSeed> menuGroups) {
}
