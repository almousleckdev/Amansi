package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.CartLine;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.TableOrderDraft;
import com.amansi.cartordering.domain.TableOrderSystemRepository;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.PublicLocation;
import com.amansi.vendormanagement.application.ScannedTableQuery;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Service
public class TableOrderService {

    private final ScannedTableQuery tables;
    private final StorefrontLocationQueryService locations;
    private final StorefrontMenuQueryService menus;
    private final TableOrderTransactions transactions;
    private final TableOrderSystemRepository system;
    private final TableCompanyViews company;
    private final Clock clock;

    public TableOrderService(
            ScannedTableQuery tables, StorefrontLocationQueryService locations, StorefrontMenuQueryService menus,
            TableOrderTransactions transactions, TableOrderSystemRepository system,
            TableCompanyViews company, Clock clock) {
        this.tables = tables;
        this.locations = locations;
        this.menus = menus;
        this.transactions = transactions;
        this.system = system;
        this.company = company;
        this.clock = clock;
    }

    public TableVisitView orderAt(UUID customerId, String code, int partySize, TableOrderRequest request) {
        var placed = transactions.recorded(customerId, request).orElseGet(() -> {
            var table = tables.find(code)
                .orElseThrow(() -> new ResourceNotFoundException("this table code does not work"));
            if (!table.takesOrders()) {
                throw new DomainException("this restaurant does not take orders at the table", "TABLE_ORDERING_OFF");
            }
            var location = locationOf(table.locationId());
            var now = clock.instant();
            var visit = new TableVisit(
                UUID.randomUUID(), location.businessId(), location.id(), table.tableId(), table.number(), customerId,
                location.businessDisplayName(), location.name(), partySize, now, null, null);
            var draft = priced(location, request);
            system.closeVisitWithoutOrders(table.tableId(), now);
            return transactions.open(customerId, visit, draft, request);
        });
        return get(customerId, placed.visitId());
    }

    public TableVisitView add(UUID customerId, UUID visitId, TableOrderRequest request) {
        var placed = transactions.recorded(customerId, request).orElseGet(() -> {
            var visit = transactions.get(customerId, visitId).visit();
            return transactions.add(customerId, visitId, priced(locationOf(visit.locationId()), request), request);
        });
        return get(customerId, placed.visitId());
    }

    public TableVisitView cancel(UUID customerId, UUID orderId) {
        return get(customerId, transactions.cancel(customerId, orderId));
    }

    public TableVisitView get(UUID customerId, UUID visitId) {
        var view = transactions.get(customerId, visitId);
        return company.seenBy(customerId, List.of(view)).getFirst()
            .at(locations.find(view.visit().locationId(), null).orElse(null));
    }

    public List<TableVisitView> open(UUID customerId) {
        return company.seenBy(customerId, transactions.open(customerId));
    }

    public Page<TableVisitView> list(UUID customerId, PageRequest pageRequest) {
        var page = transactions.list(customerId, pageRequest);
        return new Page<>(company.seenBy(customerId, page.items()), page.page(), page.size(), page.total());
    }

    private PublicLocation locationOf(UUID locationId) {
        return locations.find(locationId, null)
            .orElseThrow(() -> new DomainException("this restaurant is not available", "RESTAURANT_UNAVAILABLE"));
    }

    private TableOrderDraft priced(PublicLocation location, TableOrderRequest request) {
        var products = menus.menuOf(location.businessId()).productsById();
        var now = clock.instant();
        var lines = request.lines().stream()
            .map(line -> CartPricing.lineView(
                CartLine.reconstitute(
                    UUID.randomUUID(), line.productId(), line.optionIds(), line.quantity(),
                    Money.zero(request.expectedTotal().currency()), now, now),
                products))
            .toList();
        var reason = CartPricing.reasonFor(Optional.of(location), lines, products);
        if (reason != null) {
            throw new DomainException("cannot place the order: " + reason, reason);
        }
        var orderLines = lines.stream().map(OrderLines::of).toList();
        var total = orderLines.stream().map(OrderLine::lineTotal)
            .reduce(Money.zero(request.expectedTotal().currency()), Money::add);
        if (!total.equals(request.expectedTotal())) {
            throw new ConflictException(
                "the total has changed", "TOTAL_CHANGED",
                Map.of("total", total.amountMinorUnits(), "currency", total.currency().name()));
        }
        return new TableOrderDraft(request.payment(), total, orderLines, location.businessLogoUrl());
    }
}
