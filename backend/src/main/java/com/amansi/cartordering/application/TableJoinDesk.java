package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableBillPayment;
import com.amansi.cartordering.domain.TableCompanyRepository;
import com.amansi.cartordering.domain.TableCompanySystemRepository;
import com.amansi.cartordering.domain.TablePerson;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.cartordering.domain.TableVisitRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Component
class TableJoinDesk {

    private final TableCompanyRepository company;
    private final TableCompanySystemRepository system;
    private final TableVisitRepository visits;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    TableJoinDesk(
            TableCompanyRepository company, TableCompanySystemRepository system, TableVisitRepository visits,
            ApplicationEventPublisher events, Clock clock) {
        this.company = company;
        this.system = system;
        this.visits = visits;
        this.events = events;
        this.clock = clock;
    }

    void answer(TableVisit visit, UUID requestId, boolean welcome, UUID answeredBy) {
        visit.requireOpen();
        var request = company.findRequest(requestId).filter(found -> found.visitId().equals(visit.id()))
            .orElseThrow(() -> new ResourceNotFoundException("request not found"));
        if (request.hasAnswer(welcome)) {
            return;
        }
        var now = clock.instant();
        company.answer(request.answered(welcome, now), answeredBy, now);
        if (welcome) {
            seat(visit, request.customerId());
        }
        events.publishEvent(new TableJoinAnswered(
            request.customerId(), visit.id(), requestId, visit.businessDisplayName(), visit.tableNumber(), welcome));
    }

    void leave(TableVisit visit, TablePerson person, TableBill bill, Optional<TableBillPayment> openPayment) {
        visit.requireOpen();
        bill.orderedBy(person.customerId()).requireNothingLeft();
        if (openPayment.filter(payment -> payment.customerId().equals(person.customerId())).isPresent()) {
            throw new ConflictException("a payment is under way at this table", "TABLE_PAYMENT_IN_PROGRESS", Map.of());
        }
        company.leave(person.id(), clock.instant());
    }

    private void seat(TableVisit visit, UUID customerId) {
        var people = system.countPresent(visit.id()) + 1;
        if (people > TableVisit.LARGEST_PARTY) {
            throw new ConflictException("this table is full", "TABLE_FULL", Map.of());
        }
        if (!company.seat(TablePerson.seated(visit, customerId, clock.instant()))) {
            throw new ConflictException(
                "this person is at another table of the restaurant", "TABLE_VISIT_ELSEWHERE", Map.of());
        }
        if (people > visit.partySize()) {
            visits.growParty(visit.id(), people);
        }
    }
}
