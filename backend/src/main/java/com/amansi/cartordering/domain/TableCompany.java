package com.amansi.cartordering.domain;

import org.jspecify.annotations.Nullable;

import java.util.Comparator;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public record TableCompany(
    UUID visitId, List<TablePerson> people, List<TableJoinRequest> waiting, @Nullable TableCall call,
    Map<UUID, UUID> payerByOrder) {

    public TableCompany {
        people = List.copyOf(people);
        waiting = List.copyOf(waiting);
        payerByOrder = Map.copyOf(payerByOrder);
    }

    public Optional<TablePerson> personOf(UUID customerId) {
        return people.stream().filter(person -> person.customerId().equals(customerId))
            .max(Comparator.comparing(TablePerson::isPresent).thenComparing(TablePerson::joinedAt));
    }

    public List<TablePerson> latestOfEachCustomer() {
        return people.stream().map(TablePerson::customerId).distinct()
            .flatMap(customerId -> personOf(customerId).stream()).toList();
    }

    public TableCompany seenBy(UUID customerId) {
        if (personOf(customerId).filter(TablePerson::isPresent).isPresent()) {
            return this;
        }
        return new TableCompany(
            visitId, people.stream().filter(person -> person.customerId().equals(customerId)).toList(), List.of(), null,
            payerByOrder);
    }

    public Set<UUID> customerIds() {
        var ids = new LinkedHashSet<UUID>();
        people.forEach(person -> ids.add(person.customerId()));
        waiting.forEach(request -> ids.add(request.customerId()));
        return ids;
    }
}
