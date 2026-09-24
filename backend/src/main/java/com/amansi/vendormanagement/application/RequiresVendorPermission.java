package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.modulith.NamedInterface;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

@NamedInterface
@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.METHOD)
public @interface RequiresVendorPermission {
    VendorPermission value();
}
