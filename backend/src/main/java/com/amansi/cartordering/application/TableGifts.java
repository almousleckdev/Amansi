package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TablePerson;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.loyalty.application.LoyaltyGiftService;
import com.amansi.loyalty.application.ReadyGift;
import com.amansi.platform.api.ResourceNotFoundException;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Collectors;

@Component
class TableGifts {

    private final LoyaltyGiftService loyalty;

    TableGifts(LoyaltyGiftService loyalty) {
        this.loyalty = loyalty;
    }

    Map<UUID, List<GiftAtTable>> readyAt(List<TableVisit> visits, Map<UUID, TableCompanyView> companies) {
        var seated = visits.stream().filter(TableVisit::isOpen)
            .map(visit -> Objects.requireNonNull(companies.get(visit.id()))).toList();
        var ready = loyalty.readyAmong(seated.stream().flatMap(company -> present(company).stream())
                .map(TablePerson::customerId).distinct().toList()).stream()
            .collect(Collectors.groupingBy(ReadyGift::customerId));
        return seated.stream().collect(Collectors.toMap(
            company -> company.company().visitId(),
            company -> present(company).stream().flatMap(person -> ready.getOrDefault(person.customerId(), List.of()).stream()
                .map(gift -> new GiftAtTable(gift, person.id(), nameOf(company, person)))).toList()));
    }

    void give(UUID giftId, VendorTableVisit visit, UUID staffAccountId) {
        var offered = visit.gifts().stream().filter(gift -> gift.gift().id().equals(giftId)).findFirst()
            .orElseThrow(() -> new ResourceNotFoundException("gift not found"));
        loyalty.giveAtTable(offered.gift(), visit.visit().id(), staffAccountId);
    }

    private static List<TablePerson> present(TableCompanyView company) {
        return company.company().latestOfEachCustomer().stream().filter(TablePerson::isPresent).toList();
    }

    private static @Nullable String nameOf(TableCompanyView company, TablePerson person) {
        var customer = company.customer(person.customerId());
        return customer == null ? null : customer.name();
    }
}
