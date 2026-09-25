package com.amansi.customeridentity.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.tenancy.TenantContext;
import jakarta.persistence.EntityManager;
import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.Around;
import org.aspectj.lang.annotation.Aspect;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.util.UUID;

@Aspect
@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 100)
public class CustomerScopedTransactionAspect {

    private static final String READ_SETTING = "select current_setting('app.customer_id', true)";
    private static final String WRITE_SETTING = "select set_config('app.customer_id', ?1, true)";

    private final EntityManager entityManager;

    public CustomerScopedTransactionAspect(EntityManager entityManager) {
        this.entityManager = entityManager;
    }

    @Around("@annotation(com.amansi.customeridentity.application.CustomerScoped)")
    public Object runWithCustomerScope(ProceedingJoinPoint joinPoint) throws Throwable {
        var customerId = requireTransactionAndCustomer();
        var previous = previousSetting();
        applySetting(customerId.toString());
        Throwable failure = null;
        try {
            return joinPoint.proceed();
        } catch (Throwable thrown) {
            failure = thrown;
            throw thrown;
        } finally {
            restoreSetting(previous, failure);
        }
    }

    private void restoreSetting(String previous, Throwable failure) {
        try {
            applySetting(previous);
        } catch (RuntimeException restoreFailure) {
            if (failure == null) {
                throw restoreFailure;
            }
            failure.addSuppressed(restoreFailure);
        }
    }

    private UUID requireTransactionAndCustomer() {
        if (!TransactionSynchronizationManager.isActualTransactionActive()) {
            throw new IllegalStateException("Customer-scoped work requires a transaction");
        }
        if (TenantContext.current().isPresent()) {
            throw new IllegalStateException("Customer-scoped work must not run inside a tenant context");
        }
        var token = AuthenticatedActorContext.current()
            .orElseThrow(() -> new IllegalStateException("Customer-scoped work requires an authenticated customer"));
        if (token.actorType() != ActorType.CUSTOMER) {
            throw new IllegalStateException("Customer-scoped work requires a customer actor");
        }
        if (token.purpose() != TokenPurpose.ACCESS) {
            throw new IllegalStateException("Customer-scoped work requires an access token");
        }
        return token.accountId();
    }

    private String previousSetting() {
        var value = entityManager.createNativeQuery(READ_SETTING).getSingleResult();
        return value == null ? "" : value.toString();
    }

    private void applySetting(String value) {
        entityManager.createNativeQuery(WRITE_SETTING).setParameter(1, value).getSingleResult();
    }
}
