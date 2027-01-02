package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableCall;
import com.amansi.cartordering.domain.TableCallReason;
import com.amansi.cartordering.domain.TableCompanyRepository;
import com.amansi.cartordering.domain.TableOrderRepository;
import com.amansi.cartordering.domain.TableVisitRepository;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.platform.api.ResourceNotFoundException;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@Service
public class TableCallTransactions {

    private final TableCompanyRepository company;
    private final TableVisitRepository visits;
    private final TableOrderRepository orders;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public TableCallTransactions(
            TableCompanyRepository company, TableVisitRepository visits, TableOrderRepository orders,
            ApplicationEventPublisher events, Clock clock) {
        this.company = company;
        this.visits = visits;
        this.orders = orders;
        this.events = events;
        this.clock = clock;
    }

    @Transactional
    @CustomerScoped
    public void call(UUID customerId, UUID visitId, TableCallReason reason) {
        var visit = visits.lock(visitId).filter(found -> company.present(visitId, customerId).isPresent())
            .orElseThrow(() -> new ResourceNotFoundException("table visit not found"));
        var bill = new TableBill(orders.ofVisits(List.of(visitId)));
        var call = TableCall.ring(
            visit, bill, company.latestCall(visitId).orElse(null), customerId, reason, clock.instant());
        if (company.insert(call)) {
            events.publishEvent(new TableWaiterCalled(visit.businessId(), visitId, visit.tableNumber(), reason));
        }
    }
}
