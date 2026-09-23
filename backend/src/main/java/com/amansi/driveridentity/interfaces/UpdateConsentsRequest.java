package com.amansi.driveridentity.interfaces;

public record UpdateConsentsRequest(
    boolean terms,
    boolean privacy,
    boolean codeOfConduct,
    boolean goodStanding) {}
