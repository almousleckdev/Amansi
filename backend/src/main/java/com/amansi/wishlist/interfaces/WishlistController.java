package com.amansi.wishlist.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.wishlist.application.WishlistService;
import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/wishlist")
public class WishlistController {

    private static final int MAX_PAGE_SIZE = 50;

    private final WishlistService wishlist;

    WishlistController(WishlistService wishlist) {
        this.wishlist = wishlist;
    }

    @GetMapping
    public Page<WishlistEntryResponse> list(
            @RequestParam(required = false) @Nullable Double lat, @RequestParam(required = false) @Nullable Double lng,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        var pin = lat == null || lng == null ? null : GeoPoint.of(lat, lng);
        return wishlist.entriesOf(customerId(), pin, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(WishlistEntryResponse::from);
    }

    @GetMapping("/{businessId}")
    public WishlistStatusResponse status(@PathVariable UUID businessId) {
        return new WishlistStatusResponse(wishlist.isWishlisted(customerId(), businessId));
    }

    @PutMapping("/{businessId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void add(@PathVariable UUID businessId) {
        wishlist.add(customerId(), businessId);
    }

    @DeleteMapping("/{businessId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void remove(@PathVariable UUID businessId) {
        wishlist.remove(customerId(), businessId);
    }

    private static UUID customerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
