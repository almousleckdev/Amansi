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
public class VendorRoleCheckAspect {

    @Before("@annotation(com.amansi.vendormanagement.application.RequiresVendorRole)")
    public void checkRole(JoinPoint joinPoint) {
        var method = ((MethodSignature) joinPoint.getSignature()).getMethod();
        var allowed = method.getAnnotation(RequiresVendorRole.class).value();

        var actor = VendorStaffActorContext.current()
            .orElseThrow(() -> new AuthorizationDeniedException("no authenticated vendor staff context for a role-checked operation"));

        if (!actor.hasRole(allowed)) {
            throw new AuthorizationDeniedException("role " + actor.role() + " is not permitted to perform this operation");
        }
    }
}
