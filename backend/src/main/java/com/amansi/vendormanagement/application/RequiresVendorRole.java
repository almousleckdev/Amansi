package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.VendorStaffRole;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.METHOD)
public @interface RequiresVendorRole {
    VendorStaffRole[] value();
}
