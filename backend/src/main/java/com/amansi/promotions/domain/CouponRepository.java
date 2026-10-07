package com.amansi.promotions.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.Collection;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public interface CouponRepository {

    boolean insert(Coupon coupon);

    boolean update(Coupon coupon);

    Optional<Coupon> findById(UUID id);

    Map<String, Coupon> findByCodes(Collection<String> codes);

    java.util.List<Coupon> liveListed(java.time.Instant now);

    Page<CouponView> search(OfferFilter filter, PageRequest pageRequest);
}
