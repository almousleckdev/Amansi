package com.amansi.platform.tenancy;

public class MissingTenantContextException extends RuntimeException {

    public MissingTenantContextException() {
        super("no tenant context set for a @TenantScoped operation");
    }
}
