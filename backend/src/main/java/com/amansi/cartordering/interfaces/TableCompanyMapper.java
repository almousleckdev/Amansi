package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableCompanyView;
import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.cartordering.domain.TableBill;
import com.amansi.cartordering.domain.TableOrder;
import com.amansi.cartordering.domain.TablePerson;
import com.amansi.cartordering.domain.TableVisit;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;
import java.util.function.UnaryOperator;

final class TableCompanyMapper {

    private final TableCompanyView view;
    private final UnaryOperator<String> shownName;

    private TableCompanyMapper(TableCompanyView view, UnaryOperator<String> shownName) {
        this.view = view;
        this.shownName = shownName;
    }

    static TableCompanyMapper forFriends(TableCompanyView view) {
        return new TableCompanyMapper(view, name -> name.strip().split("\\s+")[0]);
    }

    static TableCompanyMapper forTheRestaurant(TableCompanyView view) {
        return new TableCompanyMapper(view, UnaryOperator.identity());
    }

    List<TablePersonResponse> people(TableVisit visit, TableBill bill, @Nullable UUID viewer) {
        return view.company().latestOfEachCustomer().stream()
            .map(person -> person(visit, person, bill.orderedBy(person.customerId()), person.customerId().equals(viewer)))
            .filter(person -> person.present() || person.dishes() > 0)
            .toList();
    }

    List<TableWaitingPersonResponse> waiting() {
        return view.company().waiting().stream().map(request -> new TableWaitingPersonResponse(
            request.id(), nameOf(request.customerId()), avatarOf(request.customerId()), request.expiresAt())).toList();
    }

    List<TableOrderResponse> orders(List<TableOrder> orders, TableOrderWindows windows) {
        return orders.stream().map(order -> TableOrderResponse.from(
            order, windows, view.personIdOf(order.customerId()),
            view.personIdOf(view.company().payerByOrder().get(order.id())))).toList();
    }

    private TablePersonResponse person(TableVisit visit, TablePerson person, TableBill own, boolean me) {
        return new TablePersonResponse(
            person.id(), nameOf(person.customerId()), avatarOf(person.customerId()), me, person.isPresent(), own.dishes(),
            CartPriceResponse.from(own.dueInCash()), CartPriceResponse.from(own.paid()), visit.isOpen() && own.canBePaid(),
            person.cashAskedAt());
    }

    private @Nullable String nameOf(UUID customerId) {
        var customer = view.customer(customerId);
        return customer == null || customer.name() == null || customer.name().isBlank()
            ? null : shownName.apply(customer.name());
    }

    private @Nullable String avatarOf(UUID customerId) {
        var customer = view.customer(customerId);
        return customer == null ? null : customer.avatarUrl();
    }
}
