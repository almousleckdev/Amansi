package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public record RejectedCode(String code, CouponRejection reason) {
}
