package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableCompany;
import com.amansi.cartordering.domain.TableCompanySystemRepository;
import com.amansi.customeridentity.application.CustomerProfileService;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

@Component
class TableCompanyViews {

    private final TableCompanySystemRepository system;
    private final CustomerProfileService customers;
    private final Clock clock;

    TableCompanyViews(TableCompanySystemRepository system, CustomerProfileService customers, Clock clock) {
        this.system = system;
        this.customers = customers;
        this.clock = clock;
    }

    List<TableVisitView> seenBy(UUID customerId, List<TableVisitView> views) {
        var companies = described(system.ofVisits(
            views.stream().map(view -> view.visit().id()).toList(), clock.instant()).entrySet().stream()
            .collect(Collectors.toMap(Map.Entry::getKey, entry -> entry.getValue().seenBy(customerId))));
        return views.stream().map(view -> view.with(companies.get(view.visit().id()))).toList();
    }

    Map<UUID, TableCompanyView> described(Map<UUID, TableCompany> companies) {
        var people = customers.summariesOf(companies.values().stream()
            .flatMap(company -> company.customerIds().stream()).distinct().toList());
        return companies.entrySet().stream()
            .collect(Collectors.toMap(Map.Entry::getKey, entry -> new TableCompanyView(entry.getValue(), people)));
    }
}
