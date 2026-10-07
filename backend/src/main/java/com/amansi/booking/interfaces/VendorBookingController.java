package com.amansi.booking.interfaces;

import com.amansi.booking.application.VendorBookingService;
import com.amansi.booking.domain.VendorBookingView;
import com.amansi.platform.api.ReasonRequest;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/bookings")
public class VendorBookingController {

    private static final int MAX_PAGE_SIZE = 50;

    private final VendorBookingService service;

    public VendorBookingController(VendorBookingService service) {
        this.service = service;
    }

    @GetMapping
    public Page<BookingResponse> list(
            @RequestParam(defaultValue = "REQUESTS") VendorBookingView view,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return service.list(view, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(BookingResponse::from);
    }

    @GetMapping("/counts")
    public Map<String, Long> counts() {
        var counts = new LinkedHashMap<String, Long>();
        service.counts().forEach((view, total) -> counts.put(view.name(), total));
        return counts;
    }

    @GetMapping("/{bookingId}")
    public BookingResponse get(@PathVariable UUID bookingId) {
        return BookingResponse.from(service.get(bookingId));
    }

    @PostMapping("/{bookingId}/accept")
    public BookingResponse accept(@PathVariable UUID bookingId) {
        return BookingResponse.from(service.accept(bookingId));
    }

    @PostMapping("/{bookingId}/decline")
    public BookingResponse decline(@PathVariable UUID bookingId, @Valid @RequestBody ReasonRequest request) {
        return BookingResponse.from(service.decline(bookingId, request.reason()));
    }

    @PostMapping("/{bookingId}/cancel")
    public BookingResponse cancel(@PathVariable UUID bookingId, @Valid @RequestBody ReasonRequest request) {
        return BookingResponse.from(service.cancel(bookingId, request.reason()));
    }
}
