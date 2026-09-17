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
public class TenantScopedTransactionAspect {

    private final EntityManager entityManager;

    public TenantScopedTransactionAspect(EntityManager entityManager) {
        this.entityManager = entityManager;
    }

    @Before("@annotation(com.amansi.platform.tenancy.TenantScoped)")
    public void applyTenantContext() {
        var tenantId = TenantContext.current().orElseThrow(MissingTenantContextException::new);

        entityManager
            .createNativeQuery("select set_config('app.current_business_id', :businessId, true)")
            .setParameter("businessId", tenantId.value().toString())
            .getSingleResult();
    }
}
