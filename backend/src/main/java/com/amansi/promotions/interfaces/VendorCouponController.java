package com.amansi.promotions.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.promotions.application.VendorCouponService;
import com.amansi.promotions.application.VendorOfferRemovalService;
import com.amansi.promotions.domain.CampaignFilter;
import com.amansi.promotions.domain.CampaignStatus;
import com.amansi.promotions.domain.FundingParty;
import com.amansi.promotions.domain.OfferFilter;
import com.amansi.promotions.domain.OfferKind;
import com.amansi.promotions.domain.OfferStatus;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/coupons")
public class VendorCouponController {

    private static final int MAX_PAGE_SIZE = 50;

    private final VendorCouponService service;
    private final VendorOfferRemovalService removal;

    public VendorCouponController(VendorCouponService service, VendorOfferRemovalService removal) {
        this.service = service;
        this.removal = removal;
    }

    @GetMapping
    public Page<CouponResponse> list(
            @RequestParam(required = false) @Nullable OfferStatus status, @RequestParam(required = false) @Nullable String search,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.search(new OfferFilter(status, null, null, search, true), PageRequest.of(page, size, MAX_PAGE_SIZE)).map(CouponResponse::from);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public CouponResponse create(@Valid @RequestBody CouponRequest request) {
        return CouponResponse.from(service.create(currentStaff(), request.toDetails(PromotionOwner.VENDOR)));
    }

    @PutMapping("/{id}")
    public CouponResponse update(@PathVariable UUID id, @Valid @RequestBody CouponRequest request) {
        return CouponResponse.from(service.update(id, request.toDetails(PromotionOwner.VENDOR)));
    }

    @PostMapping("/{id}/submit")
    public CouponResponse submit(@PathVariable UUID id) {
        return CouponResponse.from(service.submit(id));
    }

    @PostMapping("/{id}/pause")
    public CouponResponse pause(@PathVariable UUID id) {
        return CouponResponse.from(service.pause(id));
    }

    @PostMapping("/{id}/resume")
    public CouponResponse resume(@PathVariable UUID id) {
        return CouponResponse.from(service.resume(id));
    }

    @PostMapping("/{id}/end")
    public CouponResponse end(@PathVariable UUID id) {
        return CouponResponse.from(service.end(id));
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void remove(@PathVariable UUID id) {
        removal.remove(OfferKind.COUPON, id);
    }

    private static UUID currentStaff() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
