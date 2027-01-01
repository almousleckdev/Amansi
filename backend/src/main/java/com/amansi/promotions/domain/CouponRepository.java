package com.amansi.promotions.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.time.Instant;
import java.util.*;

public interface CouponRepository {

    boolean insert(Coupon coupon);

    boolean update(Coupon coupon);

    Optional<Coupon> findById(UUID id);

    Optional<Coupon> findOfReferral(UUID referralId, UUID holderCustomerId);

    List<CouponView> findHeldBy(UUID customerId, int limit);

    List<CouponView> findViews(Collection<UUID> ids);

    Map<String, Coupon> findByCodes(Collection<String> codes);

    List<Coupon> liveListed(Instant now);

    Page<CouponView> search(OfferFilter filter, PageRequest pageRequest);
}
