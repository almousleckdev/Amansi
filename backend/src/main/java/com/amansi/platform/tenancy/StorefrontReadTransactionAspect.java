package com.amansi.platform.tenancy;

import jakarta.persistence.EntityManager;
import org.aspectj.lang.annotation.Aspect;
import org.aspectj.lang.annotation.Before;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

@Aspect
@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 100)
public class StorefrontReadTransactionAspect {

    private final EntityManager entityManager;

    public StorefrontReadTransactionAspect(EntityManager entityManager) {
        this.entityManager = entityManager;
    }

    @Before("@annotation(com.amansi.platform.tenancy.StorefrontRead)")
    public void applyStorefrontVisibility() {
        entityManager
            .createNativeQuery("select set_config('app.storefront', 'on', true)")
            .getSingleResult();
    }
}
