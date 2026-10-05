package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.VendorOrderRepository;
import com.amansi.cartordering.domain.VendorOrderSort;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.PickupLocationQueryService;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.EnumMap;
import java.util.EnumSet;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Consumer;

@Service
public class VendorOrderService {

    public static final Set<OrderStatus> PAID_STATUSES = EnumSet.complementOf(EnumSet.of(OrderStatus.PENDING_PAYMENT));

    private final VendorOrderRepository repository;
    private final VendorResponseWindow window;
    private final Clock clock;
    private final ApplicationEventPublisher events;
    private final PickupLocationQueryService pickups;

    public VendorOrderService(
            VendorOrderRepository repository, VendorResponseWindow window, Clock clock,
            ApplicationEventPublisher events, PickupLocationQueryService pickups) {
        this.repository = repository;
        this.window = window;
        this.clock = clock;
        this.events = events;
        this.pickups = pickups;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public Page<VendorOrderDetail> list(Set<OrderStatus> statuses, VendorOrderSort sort, PageRequest pageRequest) {
        if (statuses.contains(OrderStatus.PENDING_PAYMENT)) {
            throw new IllegalArgumentException("unpaid orders are not available to vendors");
        }
        var wanted = statuses.isEmpty() ? PAID_STATUSES : statuses;
        return repository.list(wanted, sort, pageRequest).map(this::detailOf);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public Map<OrderStatus, Long> counts() {
        var counts = new EnumMap<OrderStatus, Long>(OrderStatus.class);
        PAID_STATUSES.forEach(status -> counts.put(status, 0L));
        counts.putAll(repository.counts());
        return counts;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public VendorOrderDetail get(UUID orderId) {
        return detailOf(load(orderId));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorOrderDetail accept(UUID orderId) {
        return apply(orderId, order -> order.accept(clock.instant()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorOrderDetail reject(UUID orderId, String reason) {
        return apply(orderId, order -> order.reject(clock.instant(), reason));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorOrderDetail startPreparing(UUID orderId) {
        return apply(orderId, order -> order.startPreparing(clock.instant()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorOrderDetail markReady(UUID orderId) {
        var detail = apply(orderId, order -> order.markReady(clock.instant()));
        var pickup = pickups.ofOwnLocation(detail.order().locationId());
        events.publishEvent(OrderReadyForPickup.of(detail.order(), pickup));
        return detail;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorOrderDetail cancel(UUID orderId, String reason) {
        return apply(orderId, order -> order.cancelByVendor(clock.instant(), reason));
    }

    private Order load(UUID orderId) {
        return repository.findById(orderId).orElseThrow(() -> new ResourceNotFoundException("order not found"));
    }

    private VendorOrderDetail apply(UUID orderId, Consumer<Order> transition) {
        var order = load(orderId);
        var previous = order.status();
        transition.accept(order);
        if (!repository.update(order, previous)) {
            throw new ConflictException("the order changed while it was being updated, please refresh");
        }
        return detailOf(order);
    }

    private VendorOrderDetail detailOf(Order order) {
        var respondBy = order.status() == OrderStatus.PLACED && order.paidAt() != null
            ? order.paidAt().plus(window.duration()) : null;
        return new VendorOrderDetail(order, respondBy);
    }
}
