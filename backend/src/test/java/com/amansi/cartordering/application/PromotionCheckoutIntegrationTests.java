package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ConflictException;
import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.CouponDetails;
import com.amansi.promotions.domain.CouponRepository;
import com.amansi.promotions.domain.CouponSource;
import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.DiscountTerms;
import com.amansi.promotions.domain.Funding;
import com.amansi.promotions.domain.OfferWindow;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionAudience;
import com.amansi.promotions.domain.PromotionDetails;
import com.amansi.promotions.domain.PromotionOccasion;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.promotions.domain.PromotionRepository;
import com.amansi.promotions.domain.PromotionScope;
import com.amansi.promotions.domain.PromotionSelection;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.jdbc.core.JdbcTemplate;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.tuple;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class PromotionCheckoutIntegrationTests extends PostgresIntegrationTest {

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(NOW, ZoneOffset.UTC);
        }
    }

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");
    private static final OfferWindow WINDOW = new OfferWindow(NOW.minusSeconds(86_400), NOW.plusSeconds(86_400));
    private static final UUID ADMIN = UUID.randomUUID();

    @Autowired
    OrderService orders;

    @Autowired
    CartService carts;

    @Autowired
    OrderPaymentService payments;

    @Autowired
    OrderExpiryService expiry;

    @Autowired
    @Qualifier("adminCouponRepository")
    CouponRepository coupons;

    @Autowired
    @Qualifier("adminPromotionRepository")
    PromotionRepository promotions;

    @Autowired
    @Qualifier("adminJdbcTemplate")
    JdbcTemplate jdbc;

    UUID business;
    UUID location;
    UUID riz;
    UUID large;

    @BeforeEach
    void seedRestaurant() {
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        var category = seed.category("Mains", "ACTIVE");
        riz = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        var size = seed.optionGroup(business, riz, "Size", true, 1, 1, 1);
        seed.option(business, size, "Regular", 0, 1);
        large = seed.option(business, size, "Large", 500, 2);
    }

    @AfterEach
    void clearActor() {
        AuthenticatedActorContext.clear();
    }

    private <T> T asCustomer(UUID customer, Supplier<T> action) {
        AuthenticatedActorContext.set(new AuthenticatedToken(customer, ActorType.CUSTOMER, TokenPurpose.ACCESS));
        try {
            return action.get();
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    private static DeliveryChoice near() {
        return new DeliveryChoice(
            null, 12.6968, -8.0029, "blue gate near Total", "Home", null, "Awa Traore", "+22370000000", null, null, null, null);
    }

    private UUID customerWithCart() {
        var customer = UUID.randomUUID();
        asCustomer(customer, () -> carts.addItem(customer, location, riz, List.of(large), 2));
        return customer;
    }

    private Coupon platformCoupon(String code, long amount, Integer perCustomer, Integer total) {
        var details = new CouponDetails(
            code, null, null, new DiscountTerms(DiscountTarget.FOOD, DiscountKind.FIXED, amount, null, null), Funding.platform(),
            WINDOW, total, perCustomer);
        var coupon = Coupon.create(CouponSource.MANUAL, PromotionOwner.PLATFORM, null, ADMIN, details, NOW);
        coupon.activate(ADMIN, NOW);
        coupons.insert(coupon);
        return coupon;
    }

    private void restaurantPromotion(long basisPoints) {
        restaurantPromotion(basisPoints, PromotionSelection.wholeMenu(), null);
    }

    private Promotion restaurantPromotion(long basisPoints, PromotionSelection selection, Long budget) {
        return restaurantPromotion(new DiscountTerms(DiscountTarget.FOOD, DiscountKind.PERCENTAGE, basisPoints, null, null), selection, budget);
    }

    private Promotion restaurantPromotion(DiscountTerms terms, PromotionSelection selection, Long budget) {
        var details = new PromotionDetails(
            null, "Lunch deal", null, PromotionScope.BUSINESS, List.of(), PromotionAudience.EVERYONE, terms, Funding.vendor(), null, null,
            budget, WINDOW, 0, PromotionOccasion.OTHER, selection, null, null);
        var promotion = Promotion.create(PromotionOwner.VENDOR, business, ADMIN, details, NOW);
        promotion.activate(ADMIN, NOW);
        promotions.insert(promotion);
        return promotion;
    }

    private CheckoutQuote quote(UUID customer, String... codes) {
        return asCustomer(customer, () -> orders.quote(customer, near(), List.of(codes)));
    }

    private Order place(UUID customer, Money expected, String... codes) {
        return asCustomer(customer, () -> orders.place(customer, near(), List.of(codes), expected, null));
    }

    private long usageRows(String table, String status) {
        return jdbc.queryForObject("select count(*) from promotions." + table + " where status = ?", Long.class, status);
    }

    @Test
    void aCouponLowersTheTotalAndIsShownAsALine() {
        platformCoupon("SAVE500", 500, null, null);
        var customer = customerWithCart();
        var plain = quote(customer);

        var discounted = quote(customer, "save500");

        assertThat(discounted.discount()).isEqualTo(Money.of(500, CurrencyCode.XOF));
        assertThat(discounted.total()).isEqualTo(plain.total().subtract(Money.of(500, CurrencyCode.XOF)));
        assertThat(discounted.discounts()).singleElement().satisfies(line -> {
            assertThat(line.label()).isEqualTo("SAVE500");
            assertThat(line.target()).isEqualTo("FOOD");
        });
        assertThat(discounted.canOrder()).isTrue();
    }

    @Test
    void aCodeThatCannotBeUsedIsReportedWithItsReasonAndChangesNothing() {
        var customer = customerWithCart();

        var quote = quote(customer, "NOSUCHCODE");

        assertThat(quote.discounts()).isEmpty();
        assertThat(quote.rejectedCodes()).singleElement().satisfies(rejected -> {
            assertThat(rejected.code()).isEqualTo("NOSUCHCODE");
            assertThat(rejected.reason()).isEqualTo("UNKNOWN_CODE");
        });
    }

    @Test
    void theOrderKeepsWhatWasDiscountedAndWhoPaidForIt() {
        platformCoupon("SAVE500", 500, null, null);
        restaurantPromotion(1_000);
        var customer = customerWithCart();
        var expected = quote(customer, "SAVE500");

        var order = place(customer, expected.total(), "SAVE500");

        assertThat(order.quote().discount()).isEqualTo(expected.discount());
        assertThat(order.quote().total()).isEqualTo(expected.total());
        assertThat(order.discounts()).hasSize(2);
        assertThat(order.discounts().stream().mapToLong(d -> d.platformFunded().amountMinorUnits()).sum()).isEqualTo(500);
        assertThat(order.discounts().stream().mapToLong(d -> d.vendorFunded().amountMinorUnits()).sum()).isEqualTo(600);
        var stored = asCustomer(customer, () -> orders.get(customer, order.id()));
        assertThat(stored.discounts()).hasSize(2);
        assertThat(stored.quote().total()).isEqualTo(expected.total());
    }

    @Test
    void theCustomerIsToldWhenTheTotalChangedBecauseOfADiscount() {
        platformCoupon("SAVE500", 500, null, null);
        var customer = customerWithCart();
        var withoutCode = quote(customer);

        assertThatThrownBy(() -> place(customer, withoutCode.total(), "SAVE500"))
            .isInstanceOf(ConflictException.class).hasMessageContaining("total has changed");
    }

    @Test
    void aCouponAllowedOncePerCustomerIsReservedAtPlacementAndFreedWhenTheOrderIsCancelled() {
        platformCoupon("ONCEONLY", 500, 1, null);
        var customer = customerWithCart();
        var order = place(customer, quote(customer, "ONCEONLY").total(), "ONCEONLY");

        assertThat(usageRows("coupon_redemption", "RESERVED")).isEqualTo(1);
        asCustomer(customer, () -> carts.addItem(customer, location, riz, List.of(large), 2));
        assertThat(quote(customer, "ONCEONLY").rejectedCodes()).singleElement()
            .satisfies(rejected -> assertThat(rejected.reason()).isEqualTo("USAGE_LIMIT_REACHED"));

        asCustomer(customer, () -> orders.cancel(customer, order.id(), "changed my mind"));

        assertThat(usageRows("coupon_redemption", "RELEASED")).isEqualTo(1);
        assertThat(quote(customer, "ONCEONLY").discounts()).hasSize(1);
    }

    @Test
    void aCouponGivenToOneCustomerWorksForThemAloneOverItsMinimumAndComesBackWithACancelledOrder() {
        var customer = customerWithCart();
        var given = Coupon.issueAsGift(customer, ADMIN, new CouponDetails(
            "NAGIFT2345", null, null, new DiscountTerms(DiscountTarget.FOOD, DiscountKind.FIXED, 1_000, null, 9_000L), Funding.platform(),
            WINDOW, 1, 1, false), NOW);
        assertThat(coupons.insert(given)).isTrue();

        assertThat(quote(customerWithCart(), "NAGIFT2345").rejectedCodes()).singleElement()
            .satisfies(rejected -> assertThat(rejected.reason()).isEqualTo("UNKNOWN_CODE"));
        assertThat(quote(customer, "NAGIFT2345").rejectedCodes()).singleElement()
            .satisfies(rejected -> assertThat(rejected.reason()).isEqualTo("MIN_ORDER_NOT_MET"));

        asCustomer(customer, () -> carts.addItem(customer, location, riz, List.of(large), 1));
        var order = place(customer, quote(customer, "NAGIFT2345").total(), "NAGIFT2345");
        assertThat(order.discounts()).singleElement()
            .satisfies(line -> assertThat(line.platformFunded().amountMinorUnits()).isEqualTo(1_000));

        asCustomer(customer, () -> orders.cancel(customer, order.id(), "changed my mind"));
        asCustomer(customer, () -> carts.addItem(customer, location, riz, List.of(large), 3));
        assertThat(quote(customer, "NAGIFT2345").discounts()).hasSize(1);
    }

    @Test
    void payingForTheOrderConsumesTheReservation() {
        platformCoupon("PAYME500", 500, 1, null);
        restaurantPromotion(500);
        var customer = customerWithCart();
        var order = place(customer, quote(customer, "PAYME500").total(), "PAYME500");

        payments.markPaid(order.id());

        assertThat(usageRows("coupon_redemption", "CONSUMED")).isEqualTo(1);
        assertThat(usageRows("promotion_application", "CONSUMED")).isEqualTo(1);
        assertThat(usageRows("coupon_redemption", "RESERVED")).isZero();
    }

    @Test
    void anUnpaidOrderThatExpiresFreesItsDiscounts() {
        platformCoupon("EXPIRE500", 500, 1, null);
        var customer = customerWithCart();
        var order = place(customer, quote(customer, "EXPIRE500").total(), "EXPIRE500");
        jdbc.update("update cartordering.orders set placed_at = ? where id = ?", java.sql.Timestamp.from(NOW.minusSeconds(7_200)), order.id());

        var expired = expiry.expireUnpaid();

        assertThat(expired).isEqualTo(1);
        assertThat(usageRows("coupon_redemption", "RELEASED")).isEqualTo(1);
        assertThat(usageRows("coupon_redemption", "RESERVED")).isZero();
    }

    @Test
    void twoCustomersRacingForTheLastUseOfACouponCannotBothHaveIt() throws Exception {
        platformCoupon("LASTONE5", 500, null, 1);

        assertThat(failuresWhenTwoCustomersOrderTogether("LASTONE5")).isEqualTo(1);

        assertThat(usageRows("coupon_redemption", "RESERVED")).isEqualTo(1);
    }

    @Test
    void twoCustomersRacingForTheEndOfADishPromotionsBudgetCannotBothHaveIt() throws Exception {
        restaurantPromotion(1_000, PromotionSelection.dishes(List.of(riz)), 600L);

        assertThat(failuresWhenTwoCustomersOrderTogether()).isEqualTo(1);

        assertThat(usageRows("promotion_application", "RESERVED")).isEqualTo(1);
    }

    private int failuresWhenTwoCustomersOrderTogether(String... codes) throws Exception {
        var first = customerWithCart();
        var second = customerWithCart();
        var firstTotal = quote(first, codes).total();
        var secondTotal = quote(second, codes).total();
        var start = new CountDownLatch(1);
        var pool = Executors.newFixedThreadPool(2);
        try {
            var one = pool.submit(() -> {
                start.await();
                return asCustomer(first, () -> orders.place(first, near(), List.of(codes), firstTotal, null));
            });
            var two = pool.submit(() -> {
                start.await();
                return asCustomer(second, () -> orders.place(second, near(), List.of(codes), secondTotal, null));
            });
            start.countDown();
            var failures = 0;
            for (var future : List.of(one, two)) {
                try {
                    future.get(30, TimeUnit.SECONDS);
                } catch (java.util.concurrent.ExecutionException failed) {
                    assertThat(failed.getCause()).isInstanceOf(ConflictException.class);
                    failures++;
                }
            }
            return failures;
        } finally {
            pool.shutdownNow();
        }
    }

    @Test
    void theOrderKeepsTheDiscountOfEachDish() {
        var soup = soupInGroup("Soupes");
        var promotion = restaurantPromotion(2_000, PromotionSelection.groups(List.of(soup.getKey())), null);
        var customer = customerWithCart();
        asCustomer(customer, () -> carts.addItem(customer, location, soup.getValue(), List.of(), 3));
        var expected = quote(customer);

        var order = place(customer, expected.total());

        var stored = asCustomer(customer, () -> orders.get(customer, order.id()));
        assertThat(expected.discount()).isEqualTo(Money.of(600, CurrencyCode.XOF));
        assertThat(stored.lines())
            .extracting(line -> line.discount().amountMinorUnits(), OrderLine::promotionId)
            .containsExactlyInAnyOrder(tuple(0L, null), tuple(600L, promotion.id()));
        assertThat(jdbc.queryForMap("select food_subtotal_minor_units, first_at_restaurant from promotions.promotion_application"))
            .containsEntry("food_subtotal_minor_units", 9_000L).containsEntry("first_at_restaurant", true);
    }

    @Test
    void oneOfTwoIsFreeAndTheOrderRemembersIt() {
        var promotion = restaurantPromotion(
            new DiscountTerms(DiscountTarget.FOOD, DiscountKind.ONE_FREE, 1, null, null), PromotionSelection.dishes(List.of(riz)), null);
        var customer = customerWithCart();
        asCustomer(customer, () -> carts.addItem(customer, location, riz, List.of(large), 2));

        var expected = quote(customer);
        var order = place(customer, expected.total());

        assertThat(order.quote().discount()).isEqualTo(Money.of(6_000, CurrencyCode.XOF));
        assertThat(order.lines()).singleElement().satisfies(line -> assertThat(line.promotionId()).isEqualTo(promotion.id()));
    }

    @Test
    void aSetMenuLeavesPaidOptionsToTheCustomer() {
        var drink = soupInGroup("Soups").getValue();
        restaurantPromotion(
            new DiscountTerms(DiscountTarget.FOOD, DiscountKind.SET_PRICE, 2_800, null, null),
            PromotionSelection.dishes(List.of(riz, drink)), null);
        var customer = customerWithCart();
        assertThat(quote(customer).discount().amountMinorUnits()).isZero();

        asCustomer(customer, () -> carts.addItem(customer, location, drink, List.of(), 1));
        var expected = quote(customer);
        var order = place(customer, expected.total());

        assertThat(order.quote().discount()).isEqualTo(Money.of(700, CurrencyCode.XOF));
        assertThat(order.lines().stream().mapToLong(line -> line.discount().amountMinorUnits()).sum()).isEqualTo(700);
    }

    private Map.Entry<UUID, UUID> soupInGroup(String groupName) {
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        var soup = seed.product(business, seed.category("Soups", "ACTIVE"), "Soupe", 1_000, "ACTIVE");
        var group = seed.menuGroup(business, groupName, 1);
        seed.menuGroupProduct(business, group, soup);
        return Map.entry(group, soup);
    }

    @Test
    void aPromotionPausedBetweenTheCartAndTheOrderChangesTheTotal() {
        var promotion = restaurantPromotion(2_000, PromotionSelection.dishes(List.of(riz)), null);
        var customer = customerWithCart();
        var expected = quote(customer);

        promotion.pause(PromotionOwner.VENDOR, null, NOW);
        promotions.update(promotion);

        assertThatThrownBy(() -> place(customer, expected.total()))
            .isInstanceOfSatisfying(ConflictException.class, refused -> assertThat(refused.code()).isEqualTo("TOTAL_CHANGED"));
    }

    @Test
    void aCancelledOrderGivesBackTheUseOfADishPromotion() {
        restaurantPromotion(1_000, PromotionSelection.dishes(List.of(riz)), 600L);
        var customer = customerWithCart();
        var order = place(customer, quote(customer).total());
        var next = customerWithCart();
        assertThat(quote(next).discounts()).isEmpty();

        asCustomer(customer, () -> orders.cancel(customer, order.id(), "changed my mind"));

        assertThat(quote(next).discount()).isEqualTo(Money.of(600, CurrencyCode.XOF));
    }
}
