package com.amansi.vendormanagement.application;

import java.util.Optional;

public final class VendorStaffActorContext {

    private static final ThreadLocal<ResolvedVendorStaffActor> CURRENT = new ThreadLocal<>();

    private VendorStaffActorContext() {
    }

    public static void set(ResolvedVendorStaffActor actor) {
        CURRENT.set(actor);
    }

    public static Optional<ResolvedVendorStaffActor> current() {
        return Optional.ofNullable(CURRENT.get());
    }

    public static void clear() {
        CURRENT.remove();
    }
}
