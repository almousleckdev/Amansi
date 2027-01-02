package com.amansi.booking.interfaces;

import com.amansi.booking.application.AddedBookingService;
import com.amansi.booking.application.BookingAgendaService;
import com.amansi.booking.application.BookingAttendanceService;
import com.amansi.booking.application.VendorBookingService;
import com.amansi.booking.domain.VendorBookingView;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ReasonRequest;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import org.jspecify.annotations.Nullable;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/bookings")
public class VendorBookingController {

    private static final int MAX_PAGE_SIZE = 50;

    private final VendorBookingService service;
    private final BookingAttendanceService attendance;
    private final BookingAgendaService agendas;
    private final AddedBookingService added;
    private final VendorBookingAssembler assembler;

    public VendorBookingController(
            VendorBookingService service, BookingAttendanceService attendance, BookingAgendaService agendas,
            AddedBookingService added, VendorBookingAssembler assembler) {
        this.service = service;
        this.attendance = attendance;
        this.agendas = agendas;
        this.added = added;
        this.assembler = assembler;
    }

    @GetMapping
    public Page<VendorBookingResponse> list(
            @RequestParam(defaultValue = "REQUESTS") VendorBookingView view,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var bookings = service.list(view, PageRequest.of(page, size, MAX_PAGE_SIZE));
        return new Page<>(
            assembler.describe(bookings.items()), bookings.page(), bookings.size(), bookings.total());
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public VendorBookingResponse add(@Valid @RequestBody AddBookingRequest request) {
        return assembler.describe(added.add(request.addedBy(currentStaff())));
    }

    @GetMapping("/free-times")
    public List<SlotResponse> freeTimes(
            @RequestParam UUID locationId, @RequestParam LocalDate date,
            @RequestParam @Min(1) @Max(1000) int partySize) {
        return added.freeTimes(locationId, date, partySize).stream().map(SlotResponse::from).toList();
    }

    @GetMapping("/free-tables")
    public List<TableChoiceResponse> freeTables(
            @RequestParam UUID locationId, @RequestParam LocalDate date, @RequestParam LocalTime time,
            @RequestParam @Min(1) @Max(1000) int partySize) {
        return added.tableChoices(locationId, date, time, partySize).stream().map(TableChoiceResponse::from).toList();
    }

    @GetMapping("/agenda")
    public BookingAgendaResponse agenda(@RequestParam UUID locationId, @RequestParam(required = false) @Nullable LocalDate date) {
        var agenda = agendas.of(locationId, date);
        return new BookingAgendaResponse(
            agenda.date(), agenda.seats(), agenda.tables(), agenda.waiting(), agenda.bookedDays(),
            assembler.describe(agenda.bookings()));
    }

    @GetMapping("/counts")
    public Map<String, Long> counts() {
        var counts = new LinkedHashMap<String, Long>();
        service.counts().forEach((view, total) -> counts.put(view.name(), total));
        return counts;
    }

    @GetMapping("/{bookingId}")
    public VendorBookingResponse get(@PathVariable UUID bookingId) {
        return assembler.describe(service.get(bookingId));
    }

    @PostMapping("/{bookingId}/accept")
    public VendorBookingResponse accept(
            @PathVariable UUID bookingId, @Valid @RequestBody(required = false) @Nullable ChosenTablesRequest request) {
        return assembler.describe(service.accept(bookingId, request == null ? null : request.tableIds()));
    }

    @PostMapping("/{bookingId}/decline")
    public VendorBookingResponse decline(@PathVariable UUID bookingId, @Valid @RequestBody ReasonRequest request) {
        return assembler.describe(service.decline(bookingId, request.reason()));
    }

    @PostMapping("/{bookingId}/cancel")
    public VendorBookingResponse cancel(@PathVariable UUID bookingId, @Valid @RequestBody ReasonRequest request) {
        return assembler.describe(service.cancel(bookingId, request.reason()));
    }

    @GetMapping("/{bookingId}/tables")
    public List<TableChoiceResponse> tableChoices(@PathVariable UUID bookingId) {
        return service.tableChoices(bookingId).stream().map(TableChoiceResponse::from).toList();
    }

    @PutMapping("/{bookingId}/tables")
    public VendorBookingResponse moveTo(@PathVariable UUID bookingId, @Valid @RequestBody MoveTablesRequest request) {
        return assembler.describe(service.moveTo(bookingId, request.tableIds(), currentStaff(), request.message()));
    }

    @PostMapping("/{bookingId}/arrived")
    public VendorBookingResponse arrived(@PathVariable UUID bookingId) {
        return assembler.describe(attendance.arrived(bookingId, currentStaff()));
    }

    @PostMapping("/{bookingId}/no-show")
    public VendorBookingResponse didNotCome(@PathVariable UUID bookingId) {
        return assembler.describe(attendance.didNotCome(bookingId, currentStaff()));
    }

    @PostMapping("/{bookingId}/left")
    public VendorBookingResponse left(@PathVariable UUID bookingId) {
        return assembler.describe(attendance.left(bookingId));
    }

    @DeleteMapping("/{bookingId}/attendance")
    public VendorBookingResponse clearAttendance(@PathVariable UUID bookingId) {
        return assembler.describe(attendance.cleared(bookingId));
    }

    private static UUID currentStaff() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
