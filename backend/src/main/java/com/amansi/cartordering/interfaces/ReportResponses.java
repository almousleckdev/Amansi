package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.SalesReports.Commissions;
import com.amansi.cartordering.application.SalesReports.Customers;
import com.amansi.cartordering.application.SalesReports.Earnings;
import com.amansi.cartordering.application.SalesReports.PlatformOverview;
import com.amansi.cartordering.application.SalesReports.PlatformSales;
import com.amansi.cartordering.application.SalesReports.Sales;
import com.amansi.cartordering.domain.OrderReports.BalancePage;
import com.amansi.cartordering.domain.OrderReports.BusinessBalance;
import com.amansi.cartordering.domain.OrderReports.BusinessSales;
import com.amansi.cartordering.domain.OrderReports.CustomerFigures;
import com.amansi.cartordering.domain.OrderReports.DailyCustomers;
import com.amansi.cartordering.domain.OrderReports.DailyPoint;
import com.amansi.cartordering.domain.OrderReports.FrequencyBucket;
import com.amansi.cartordering.domain.OrderReports.HourlyCell;
import com.amansi.cartordering.domain.OrderReports.LocationSales;
import com.amansi.cartordering.domain.OrderReports.ProductSales;
import com.amansi.cartordering.domain.OrderReports.SalesFigures;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.sharedkernel.ReportPeriod;
import com.amansi.sharedkernel.CurrencyCode;

import java.time.Instant;
import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public final class ReportResponses {

    public static final String CURRENCY = CurrencyCode.XOF.name();

    private ReportResponses() {
    }

    public record Period(LocalDate from, LocalDate to, long days) {

        static Period of(ReportPeriod period) {
            return new Period(period.from(), period.to(), period.days());
        }
    }

    public record Figures(
        long orders, long foodSales, long total, long deliveryFees, long serviceFees, long driverFees,
        long averageOrder, long refundedOrders, long refundedFoodSales, long grossFoodSales) {

        static Figures of(SalesFigures figures) {
            return new Figures(
                figures.orders(), figures.foodSales(), figures.total(), figures.deliveryFees(), figures.serviceFees(),
                figures.driverFees(), figures.averageOrder(), figures.refundedOrders(), figures.refundedFoodSales(),
                figures.grossFoodSales());
        }
    }

    public record Day(
        LocalDate date, long orders, long foodSales, long total, long refundedFoodSales, long deliveryFees,
        long serviceFees, long driverFees) {

        static List<Day> of(List<DailyPoint> points) {
            return points.stream()
                .map(point -> new Day(
                    point.date(), point.orders(), point.foodSales(), point.total(), point.refundedFoodSales(),
                    point.deliveryFees(), point.serviceFees(), point.driverFees()))
                .toList();
        }
    }

    public record Product(String name, long quantity, long foodSales) {

        static List<Product> of(List<ProductSales> products) {
            return products.stream().map(p -> new Product(p.name(), p.quantity(), p.foodSales())).toList();
        }
    }

    public record Hour(int weekday, int hour, long orders) {

        static List<Hour> of(List<HourlyCell> cells) {
            return cells.stream().map(c -> new Hour(c.weekday(), c.hour(), c.orders())).toList();
        }
    }

    public record Location(UUID id, String name, long orders, long foodSales) {

        static List<Location> of(List<LocationSales> locations) {
            return locations.stream().map(l -> new Location(l.id(), l.name(), l.orders(), l.foodSales())).toList();
        }
    }

    public record Business(
        UUID id, String name, long orders, long foodSales, long serviceFees, long driverFees, long total) {

        static List<Business> of(List<BusinessSales> businesses) {
            return businesses.stream()
                .map(b -> new Business(
                    b.id(), b.name(), b.orders(), b.foodSales(), b.serviceFees(), b.driverFees(), b.total()))
                .toList();
        }
    }

    public record CustomerCounts(long unique, long newCustomers, long returning) {

        static CustomerCounts of(CustomerFigures figures) {
            return new CustomerCounts(figures.unique(), figures.newCustomers(), figures.returning());
        }
    }

    public record CustomerDay(LocalDate date, long newCustomers, long returningCustomers) {

        static List<CustomerDay> of(List<DailyCustomers> days) {
            return days.stream().map(d -> new CustomerDay(d.date(), d.newCustomers(), d.returningCustomers())).toList();
        }
    }

    public record Frequency(String label, long customers) {

        static List<Frequency> of(List<FrequencyBucket> buckets) {
            return buckets.stream().map(b -> new Frequency(b.label(), b.customers())).toList();
        }
    }

    public record SalesResponse(
        String currency, Period period, Figures current, Figures previous, List<Day> daily, List<Product> topProducts,
        List<Hour> hourly, List<Location> locations) {

        public static SalesResponse of(Sales sales) {
            return new SalesResponse(
                CURRENCY, Period.of(sales.period()), Figures.of(sales.current()), Figures.of(sales.previous()),
                Day.of(sales.daily()), Product.of(sales.topProducts()), Hour.of(sales.hourly()),
                Location.of(sales.locations()));
        }
    }

    public record CustomersResponse(
        String currency, Period period, CustomerCounts current, CustomerCounts previous, long orders,
        long previousOrders, double ordersPerCustomer, double previousOrdersPerCustomer, List<CustomerDay> daily,
        List<Frequency> frequency) {

        public static CustomersResponse of(Customers customers) {
            return new CustomersResponse(
                CURRENCY, Period.of(customers.period()), CustomerCounts.of(customers.current()),
                CustomerCounts.of(customers.previous()), customers.orders(), customers.previousOrders(),
                customers.ordersPerCustomer(), customers.previousOrdersPerCustomer(),
                CustomerDay.of(customers.daily()), Frequency.of(customers.frequency()));
        }
    }

    public record EarningsResponse(
        String currency, Period period, Figures current, Figures previous, Figures lifetime, List<Day> daily,
        List<Location> locations) {

        public static EarningsResponse of(Earnings earnings) {
            return new EarningsResponse(
                CURRENCY, Period.of(earnings.period()), Figures.of(earnings.current()),
                Figures.of(earnings.previous()), Figures.of(earnings.lifetime()), Day.of(earnings.daily()),
                Location.of(earnings.locations()));
        }
    }

    public record OverviewResponse(
        String currency, Period period, Figures current, Figures previous, CustomerCounts customers,
        CustomerCounts previousCustomers, long activeBusinesses, long previousActiveBusinesses, List<Day> daily,
        List<Business> topBusinesses, Map<String, Long> pipeline) {

        public static OverviewResponse of(PlatformOverview overview) {
            var pipeline = new LinkedHashMap<String, Long>();
            for (var status : List.of(
                OrderStatus.PENDING_PAYMENT, OrderStatus.PLACED, OrderStatus.ACCEPTED, OrderStatus.PREPARING,
                OrderStatus.READY_FOR_PICKUP)) {
                pipeline.put(status.name(), overview.pipeline().getOrDefault(status, 0L));
            }
            return new OverviewResponse(
                CURRENCY, Period.of(overview.period()), Figures.of(overview.current()),
                Figures.of(overview.previous()), CustomerCounts.of(overview.customers()),
                CustomerCounts.of(overview.previousCustomers()), overview.activeBusinesses(),
                overview.previousActiveBusinesses(), Day.of(overview.daily()), Business.of(overview.topBusinesses()),
                pipeline);
        }
    }

    public record PlatformSalesResponse(
        String currency, Period period, Figures current, Figures previous, List<Day> daily, List<Business> businesses,
        List<Product> topProducts, List<Hour> hourly) {

        public static PlatformSalesResponse of(PlatformSales sales) {
            return new PlatformSalesResponse(
                CURRENCY, Period.of(sales.period()), Figures.of(sales.current()), Figures.of(sales.previous()),
                Day.of(sales.daily()), Business.of(sales.businesses()), Product.of(sales.topProducts()),
                Hour.of(sales.hourly()));
        }
    }

    public record CommissionsResponse(
        String currency, Period period, Figures current, Figures previous, List<Day> daily,
        List<Business> businesses) {

        public static CommissionsResponse of(Commissions commissions) {
            return new CommissionsResponse(
                CURRENCY, Period.of(commissions.period()), Figures.of(commissions.current()),
                Figures.of(commissions.previous()), Day.of(commissions.daily()), Business.of(commissions.businesses()));
        }
    }

    public record Balance(
        UUID id, String name, long orders, long grossFoodSales, long refundedFoodSales, long awaitingPayout,
        Instant lastSaleAt) {

        static Balance of(BusinessBalance balance) {
            return new Balance(
                balance.id(), balance.name(), balance.orders(), balance.grossFoodSales(),
                balance.refundedFoodSales(), balance.awaitingPayout(), balance.lastSaleAt());
        }
    }

    public record BalancesResponse(
        String currency, List<Balance> items, int page, int size, long total, long awaitingPayoutTotal) {

        public static BalancesResponse of(BalancePage page) {
            return new BalancesResponse(
                CURRENCY, page.items().stream().map(Balance::of).toList(), page.page(), page.size(), page.total(),
                page.awaitingPayoutTotal());
        }
    }
}
