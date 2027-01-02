package com.amansi.booking.interfaces;

import com.amansi.booking.application.VendorPartyService;
import com.amansi.booking.domain.PartyRequest;
import com.amansi.booking.domain.PartyView;
import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.platform.api.ReasonRequest;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalTime;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/parties")
public class VendorPartyController {

    private static final int MAX_PAGE_SIZE = 50;

    private final VendorPartyService parties;
    private final CustomerProfileService customers;

    VendorPartyController(VendorPartyService parties, CustomerProfileService customers) {
        this.parties = parties;
        this.customers = customers;
    }

    @GetMapping
    public Page<VendorPartyResponse> list(
            @RequestParam(defaultValue = "OPEN") PartyView view, @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var found = parties.list(view, PageRequest.of(page, size, MAX_PAGE_SIZE));
        return new Page<>(describe(found.items()), found.page(), found.size(), found.total());
    }

    @GetMapping("/{partyId}")
    public VendorPartyResponse get(@PathVariable UUID partyId) {
        return describe(parties.get(partyId));
    }

    @GetMapping("/{partyId}/tables")
    public List<TableChoiceResponse> tables(@PathVariable UUID partyId, @RequestParam LocalTime time) {
        return parties.tableChoices(partyId, time).stream().map(TableChoiceResponse::from).toList();
    }

    @PutMapping("/{partyId}/proposal")
    public VendorPartyResponse propose(@PathVariable UUID partyId, @Valid @RequestBody ProposePartyRequest request) {
        return describe(parties.propose(partyId, request.toOffer()));
    }

    @PostMapping("/{partyId}/decline")
    public VendorPartyResponse decline(@PathVariable UUID partyId, @Valid @RequestBody ReasonRequest request) {
        return describe(parties.decline(partyId, request.reason()));
    }

    private VendorPartyResponse describe(PartyRequest party) {
        return describe(List.of(party)).getFirst();
    }

    private List<VendorPartyResponse> describe(List<PartyRequest> described) {
        var tables = parties.tablesOf(described);
        var visits = parties.visitsOf(described);
        var clients = customers.summariesOf(described.stream().map(PartyRequest::customerId).distinct().toList());
        return described.stream()
            .map(party -> new VendorPartyResponse(
                PartyResponse.from(party, tables.getOrDefault(party.id(), List.of())),
                BookingClientResponse.from(
                    clients.get(party.customerId()), visits.getOrDefault(party.customerId(), 0))))
            .toList();
    }
}
