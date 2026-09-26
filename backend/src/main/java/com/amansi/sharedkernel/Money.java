package com.amansi.sharedkernel;

public record Money(long amountMinorUnits, CurrencyCode currency) {

    public Money {
        if (amountMinorUnits < 0) {
            throw new IllegalArgumentException("amountMinorUnits must not be negative");
        }
        if (currency == null) {
            throw new IllegalArgumentException("currency is required");
        }
    }

    public static Money of(long amountMinorUnits, CurrencyCode currency) {
        return new Money(amountMinorUnits, currency);
    }

    public static Money zero(CurrencyCode currency) {
        return new Money(0, currency);
    }

    public boolean isZero() {
        return amountMinorUnits == 0;
    }

    public Money add(Money other) {
        requireSameCurrency(other);
        return new Money(this.amountMinorUnits + other.amountMinorUnits, currency);
    }

    public Money subtract(Money other) {
        requireSameCurrency(other);
        return new Money(this.amountMinorUnits - other.amountMinorUnits, currency);
    }

    public Money times(long factor) {
        return new Money(Math.multiplyExact(amountMinorUnits, factor), currency);
    }

    private void requireSameCurrency(Money other) {
        if (this.currency != other.currency) {
            throw new IllegalArgumentException(
                "cannot combine %s and %s".formatted(this.currency, other.currency));
        }
    }
}
