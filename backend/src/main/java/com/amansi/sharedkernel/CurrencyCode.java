package com.amansi.sharedkernel;

public enum CurrencyCode {

    XOF(0),
    USD(2);

    private final int minorUnitDecimalPlaces;

    CurrencyCode(int minorUnitDecimalPlaces) {
        this.minorUnitDecimalPlaces = minorUnitDecimalPlaces;
    }

    public int minorUnitDecimalPlaces() {
        return minorUnitDecimalPlaces;
    }
}
