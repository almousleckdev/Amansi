package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.RequestAlreadyUsedException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.BusinessSubscription;
import com.amansi.vendormanagement.domain.SubscriptionFilter;
import com.amansi.vendormanagement.domain.SubscriptionOverview;
import com.amansi.vendormanagement.domain.SubscriptionPolicy;
import com.amansi.vendormanagement.domain.SubscriptionRepository;
import com.amansi.vendormanagement.domain.SubscriptionStatus;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.Collection;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Service
public class SubscriptionService {

    private static final String LAPSE_REASON = "Monthly subscription unpaid after the grace period";
    private static final String BUSINESS_RESOURCE = "Business";

    private final SubscriptionRepository repository;
    private final BusinessRepository businesses;
    private final BusinessAdminService businessAdmin;
    private final AdminActionAuditor auditor;
    private final SubscriptionPolicy policy;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public SubscriptionService(
            SubscriptionRepository repository, BusinessRepository businesses, BusinessAdminService businessAdmin,
            AdminActionAuditor auditor, SubscriptionPolicy policy,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, ApplicationEventPublisher events, Clock clock) {
        this.events = events;
        this.repository = repository;
        this.businesses = businesses;
        this.businessAdmin = businessAdmin;
        this.auditor = auditor;
        this.policy = policy;
        this.transaction = transaction;
        this.clock = clock;
    }

    public void start(UUID businessId) {
        if (repository.find(businessId).isEmpty()) {
            repository.insert(BusinessSubscription.start(businessId, policy, clock.instant()));
        }
    }

    public Set<UUID> lapsedAmong(Collection<UUID> businessIds) {
        return repository.dueBefore(businessIds, clock.instant().minus(policy.grace()));
    }

    @RequiresPermission(Permission.SUBSCRIPTION_READ)
    public Page<SubscriptionView> list(SubscriptionFilter filter, PageRequest pageRequest) {
        var now = clock.instant();
        return repository.search(filter, now, policy, pageRequest).map(overview -> viewOf(overview, now));
    }

    @RequiresPermission(Permission.SUBSCRIPTION_READ)
    public SubscriptionDetail detail(UUID businessId) {
        return detailOf(businessId);
    }

    @RequiresPermission(Permission.SUBSCRIPTION_READ)
    public SubscriptionPolicy policy() {
        return policy;
    }

    @RequiresPermission(Permission.SUBSCRIPTION_MANAGE)
    public SubscriptionDetail recordPayment(
            UUID businessId, int months, String reference, @Nullable UUID requestId) {
        var now = clock.instant();
        var recordedBy = auditor.currentAdminId().orElse(null);
        var recorded = transaction.execute(status -> {
            var subscription = repository.findForUpdate(businessId)
                .orElseThrow(() -> new ResourceNotFoundException("no subscription for this restaurant"));
            if (wasAlreadyRecorded(businessId, months, reference, requestId)) {
                return false;
            }
            requireUnusedReference(businessId, reference);
            var wasSuspendedForNonPayment = subscription.suspendedForNonPayment();
            var payment = subscription.recordPayment(months, reference, recordedBy, now, policy);
            if (wasSuspendedForNonPayment) {
                subscription.clearSuspension(now);
            }
            if (!repository.update(subscription)) {
                throw new ConflictException("the subscription changed, please try again");
            }
            repository.insertPayment(payment, requestId);
            if (wasSuspendedForNonPayment) {
                reactivateIfStillSuspended(businessId);
            }
            events.publishEvent(new SubscriptionPaymentRecorded(businessId, months));
            return true;
        });
        if (Boolean.TRUE.equals(recorded)) {
            auditor.record(
                "SUBSCRIPTION_PAYMENT_RECORDED", BUSINESS_RESOURCE, businessId.toString(),
                months + " month(s), ref " + reference.trim());
        }
        return detailOf(businessId);
    }

    private boolean wasAlreadyRecorded(UUID businessId, int months, String reference, @Nullable UUID requestId) {
        if (requestId == null) {
            return false;
        }
        var payment = repository.findPaymentByRequestId(businessId, requestId);
        if (payment.isEmpty()) {
            return false;
        }
        if (payment.get().months() != months || !payment.get().hasReference(reference)) {
            throw new RequestAlreadyUsedException();
        }
        return true;
    }

    private void requireUnusedReference(UUID businessId, String reference) {
        repository.paymentsOf(businessId).stream()
            .filter(payment -> payment.hasReference(reference))
            .findFirst()
            .ifPresent(payment -> {
                throw new ConflictException(
                    "this reference was already used for a payment of %d %s recorded on %s".formatted(
                        payment.amountMinorUnits(), payment.currency(),
                        LocalDate.ofInstant(payment.paidAt(), ZoneOffset.UTC)),
                    "PAYMENT_REFERENCE_USED", Map.of());
            });
    }

    @TenantScoped
    @RequiresVendorPermission(VendorPermission.FINANCE_READ)
    public SubscriptionDetail mySubscription() {
        var businessId = TenantContext.current().map(TenantId::value).orElseThrow(MissingTenantContextException::new);
        return detailOf(businessId);
    }

    public int enforce() {
        var now = clock.instant();
        var suspended = 0;
        for (var businessId : repository.activeBusinessesDueBefore(now.minus(policy.grace()))) {
            if (suspendForNonPayment(businessId, now)) {
                suspended++;
            }
        }
        return suspended;
    }

    private boolean suspendForNonPayment(UUID businessId, Instant now) {
        var done = Boolean.TRUE.equals(transaction.execute(status -> {
            var subscription = repository.find(businessId).orElse(null);
            var business = businesses.findById(TenantId.of(businessId)).orElse(null);
            if (subscription == null || business == null || business.status() != BusinessStatus.ACTIVE
                    || subscription.status(now, policy) != SubscriptionStatus.LAPSED) {
                return false;
            }
            subscription.markSuspendedForNonPayment(now);
            if (!repository.update(subscription)) {
                return false;
            }
            businessAdmin.suspend(TenantId.of(businessId), LAPSE_REASON);
            events.publishEvent(new SubscriptionLapsed(businessId));
            return true;
        }));
        if (done) {
            auditor.recordSystem("BUSINESS_SUSPENDED_FOR_SUBSCRIPTION", BUSINESS_RESOURCE, businessId.toString(), LAPSE_REASON);
        }
        return done;
    }

    private void reactivateIfStillSuspended(UUID businessId) {
        businesses.findById(TenantId.of(businessId))
            .filter(business -> business.status() == BusinessStatus.SUSPENDED)
            .ifPresent(business -> businessAdmin.reactivate(business.id()));
    }

    private SubscriptionDetail detailOf(UUID businessId) {
        var now = clock.instant();
        var subscription = repository.find(businessId)
            .orElseThrow(() -> new ResourceNotFoundException("no subscription for this restaurant"));
        var business = businesses.findById(TenantId.of(businessId))
            .orElseThrow(() -> new ResourceNotFoundException("business not found: " + businessId));
        var payments = repository.paymentsOf(businessId);
        var lastPaymentAt = payments.isEmpty() ? null : payments.getFirst().paidAt();
        return new SubscriptionDetail(
            new SubscriptionView(
                businessId, business.displayName(), business.status(), subscription.monthlyFee(), subscription.dueAt(),
                subscription.graceEndsAt(policy), subscription.status(now, policy), subscription.suspendedForNonPayment(),
                lastPaymentAt),
            payments);
    }

    private SubscriptionView viewOf(SubscriptionOverview overview, Instant now) {
        var dueAt = overview.dueAt();
        var graceEndsAt = dueAt.plus(policy.grace());
        var status = now.isBefore(dueAt) ? SubscriptionStatus.CURRENT
            : now.isBefore(graceEndsAt) ? SubscriptionStatus.GRACE : SubscriptionStatus.LAPSED;
        return new SubscriptionView(
            overview.businessId(), overview.businessName(), overview.businessStatus(),
            Money.of(overview.monthlyFeeMinorUnits(), CurrencyCode.XOF),
            dueAt, graceEndsAt, status, overview.suspendedForNonPayment(), overview.lastPaymentAt());
    }
}
