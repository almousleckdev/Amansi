package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableBillPaymentRepository;
import com.amansi.cartordering.domain.TableCompanyRepository;
import com.amansi.cartordering.domain.TableOrderRepository;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.cartordering.domain.TableVisitRepository;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@Service
public class VendorTableCompanyService {

    private final TableCompanyRepository company;
    private final TableVisitRepository visits;
    private final TableOrderRepository orders;
    private final TableBillPaymentRepository payments;
    private final TableJoinDesk desk;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public VendorTableCompanyService(
            TableCompanyRepository company, TableVisitRepository visits, TableOrderRepository orders,
            TableBillPaymentRepository payments, TableJoinDesk desk, ApplicationEventPublisher events, Clock clock) {
        this.company = company;
        this.visits = visits;
        this.orders = orders;
        this.payments = payments;
        this.desk = desk;
        this.events = events;
        this.clock = clock;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public void answerRequest(UUID staffAccountId, UUID visitId, UUID requestId, boolean welcome) {
        desk.answer(locked(visitId), requestId, welcome, staffAccountId);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public void remove(UUID visitId, UUID personId) {
        var visit = locked(visitId);
        var person = company.findPerson(visitId, personId)
            .orElseThrow(() -> new ResourceNotFoundException("person not found"));
        if (person.isPresent()) {
            desk.leave(visit, person, new TableBill(orders.ofVisits(List.of(visitId))), payments.openOf(visitId));
        }
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public void answerCall(UUID staffAccountId, UUID visitId, UUID callId) {
        var visit = locked(visitId);
        var call = company.latestCall(visitId).filter(latest -> latest.id().equals(callId))
            .orElseThrow(() -> new ResourceNotFoundException("call not found"));
        if (company.answerCall(visitId, callId, staffAccountId, clock.instant())) {
            events.publishEvent(new TableWaiterComing(call.customerId(), visitId, visit.businessDisplayName()));
        }
    }

    private TableVisit locked(UUID visitId) {
        return visits.lock(visitId).orElseThrow(() -> new ResourceNotFoundException("table visit not found"));
    }
}
