package com.amansi.booking.interfaces;

import com.amansi.booking.application.PartyService;
import com.amansi.booking.domain.PartyRequest;
import com.amansi.booking.domain.PartyView;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/parties")
public class PartyController {

    private static final int MAX_PAGE_SIZE = 50;

    private final PartyService parties;

    PartyController(PartyService parties) {
        this.parties = parties;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public PartyResponse ask(@Valid @RequestBody CreatePartyRequest request) {
        return describe(parties.ask(AuthenticatedActorContext.current().orElseThrow().accountId(), request.toNewParty()));
    }

    @GetMapping
    public Page<PartyResponse> list(
            @RequestParam(defaultValue = "OPEN") PartyView view, @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var found = parties.list(view, PageRequest.of(page, size, MAX_PAGE_SIZE));
        return new Page<>(describe(found.items()), found.page(), found.size(), found.total());
    }

    @GetMapping("/{partyId}")
    public PartyResponse get(@PathVariable UUID partyId) {
        return describe(parties.get(partyId));
    }

    @PostMapping("/{partyId}/accept")
    public PartyResponse accept(@PathVariable UUID partyId, @Valid @RequestBody AcceptPartyRequest request) {
        return describe(parties.accept(partyId, request.proposalId()));
    }

    @PostMapping("/{partyId}/cancel")
    public PartyResponse cancel(@PathVariable UUID partyId) {
        return describe(parties.cancel(partyId));
    }

    private PartyResponse describe(PartyRequest party) {
        return describe(List.of(party)).getFirst();
    }

    private List<PartyResponse> describe(List<PartyRequest> described) {
        var tables = parties.tablesOf(described);
        return described.stream()
            .map(party -> PartyResponse.from(party, tables.getOrDefault(party.id(), List.of())))
            .toList();
    }
}
