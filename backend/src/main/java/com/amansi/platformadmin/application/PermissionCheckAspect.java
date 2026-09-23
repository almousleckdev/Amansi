package com.amansi.platformadmin.application;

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
public class PermissionCheckAspect {

    @Before("@annotation(com.amansi.platformadmin.application.RequiresPermission)")
    public void checkPermission(JoinPoint joinPoint) {
        var method = ((MethodSignature) joinPoint.getSignature()).getMethod();
        var required = method.getAnnotation(RequiresPermission.class).value();

        var actor = AdminActorContext.current()
            .orElseThrow(() -> new AuthorizationDeniedException("no authenticated admin context for a permission-checked operation"));

        if (!actor.hasPermission(required)) {
            throw new AuthorizationDeniedException("missing required permission: " + required);
        }
    }
}
