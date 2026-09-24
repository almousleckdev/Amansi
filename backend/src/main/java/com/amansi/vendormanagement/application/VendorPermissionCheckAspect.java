package com.amansi.vendormanagement.application;

import com.amansi.platform.api.AuthorizationDeniedException;
import org.aspectj.lang.JoinPoint;
import org.aspectj.lang.annotation.Aspect;
import org.aspectj.lang.annotation.Before;
import org.aspectj.lang.reflect.MethodSignature;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

@Aspect
@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 100)
public class VendorPermissionCheckAspect {

    @Before("@annotation(com.amansi.vendormanagement.application.RequiresVendorPermission)")
    public void checkPermission(JoinPoint joinPoint) {
        var method = ((MethodSignature) joinPoint.getSignature()).getMethod();
        var required = method.getAnnotation(RequiresVendorPermission.class).value();

        var actor = VendorStaffActorContext.current()
            .orElseThrow(() -> new AuthorizationDeniedException("no authenticated vendor staff context for a permission-checked operation"));

        if (!actor.can(required)) {
            throw new AuthorizationDeniedException("role " + actor.role() + " lacks permission " + required);
        }
    }
}
