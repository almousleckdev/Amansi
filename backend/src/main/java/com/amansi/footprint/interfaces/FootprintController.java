package com.amansi.footprint.interfaces;

import com.amansi.footprint.application.FootprintService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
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
@RequestMapping("/api/v1/customer/footprints")
public class FootprintController {

    private static final int MAX_PAGE_SIZE = 50;

    private final FootprintService footprints;

    FootprintController(FootprintService footprints) {
        this.footprints = footprints;
    }

    @GetMapping
    public Page<FootprintEntryResponse> list(
            @RequestParam(required = false) @Nullable Double lat, @RequestParam(required = false) @Nullable Double lng,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        var pin = lat == null || lng == null ? null : GeoPoint.of(lat, lng);
        return footprints.entriesOf(customerId(), pin, PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(FootprintEntryResponse::from);
    }

    @PutMapping("/{businessId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void record(@PathVariable UUID businessId) {
        footprints.record(customerId(), businessId);
    }

    @DeleteMapping("/{businessId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void remove(@PathVariable UUID businessId) {
        footprints.remove(customerId(), businessId);
    }

    @DeleteMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void clear() {
        footprints.clear(customerId());
    }

    private static UUID customerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
