package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableCompany;
import com.amansi.cartordering.domain.TablePerson;
import com.amansi.customeridentity.application.CustomerSummary;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.Map;
import java.util.UUID;

public record TableCompanyView(TableCompany company, Map<UUID, CustomerSummary> customers) {

    public TableCompanyView {
        customers = Map.copyOf(customers);
    }

    static TableCompanyView unknown(UUID visitId) {
        return new TableCompanyView(new TableCompany(visitId, List.of(), List.of(), null, Map.of()), Map.of());
    }

    public @Nullable UUID personIdOf(@Nullable UUID customerId) {
        return customerId == null ? null : company.personOf(customerId).map(TablePerson::id).orElse(null);
    }

    public @Nullable CustomerSummary customer(UUID customerId) {
        return customers.get(customerId);
    }
}
