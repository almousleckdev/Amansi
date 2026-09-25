package com.amansi.platform.tenancy;

import jakarta.persistence.EntityManager;
import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.Around;
import org.aspectj.lang.annotation.Aspect;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronizationManager;

@Aspect
@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 100)
public class StorefrontReadTransactionAspect {

    private static final String READ_SETTING = "select current_setting('app.storefront', true)";
    private static final String WRITE_SETTING = "select set_config('app.storefront', ?1, true)";

    private final EntityManager entityManager;

    public StorefrontReadTransactionAspect(EntityManager entityManager) {
        this.entityManager = entityManager;
    }

    @Around("@annotation(com.amansi.platform.tenancy.StorefrontRead)")
    public Object runWithStorefrontVisibility(ProceedingJoinPoint joinPoint) throws Throwable {
        requireReadOnlyTransactionWithoutTenant();
        var previous = previousSetting();
        applySetting("on");
        try {
            return joinPoint.proceed();
        } finally {
            applySetting(previous);
        }
    }

    private void requireReadOnlyTransactionWithoutTenant() {
        if (!TransactionSynchronizationManager.isActualTransactionActive()
                || !TransactionSynchronizationManager.isCurrentTransactionReadOnly()) {
            throw new IllegalStateException("Storefront reads require their own read-only transaction");
        }
        if (TenantContext.current().isPresent()) {
            throw new IllegalStateException("Storefront reads must not run inside a tenant context");
        }
    }

    private String previousSetting() {
        var value = entityManager.createNativeQuery(READ_SETTING).getSingleResult();
        return value == null ? "" : value.toString();
    }

    private void applySetting(String value) {
        entityManager.createNativeQuery(WRITE_SETTING).setParameter(1, value).getSingleResult();
    }
}
