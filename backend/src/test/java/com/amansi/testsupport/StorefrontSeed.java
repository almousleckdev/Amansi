package com.amansi.testsupport;

import com.amansi.vendormanagement.domain.TableCode;
import org.springframework.jdbc.core.JdbcTemplate;

import java.sql.Timestamp;
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalTime;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

public class StorefrontSeed {

    private static final AtomicInteger STAFF_PHONE_SEQUENCE = new AtomicInteger();

    private final JdbcTemplate jdbc;

    public StorefrontSeed(String jdbcUrl) {
        this.jdbc = new JdbcTemplate(SeedDataSource.of(jdbcUrl));
    }

    public void reset() {
        DeadlockRetry.run(() -> jdbc.execute("""
            truncate paymentscommission.payment_webhook_event, paymentscommission.payment, paymentscommission.tip,
                loyalty.gift, loyalty.stamp, loyalty.card, loyalty.programme, promotions.coupon_gift, promotions.coupon_redemption, promotions.promotion_application, promotions.promotion_location, promotions.promotion_item,
                promotions.coupon, promotions.promotion, promotions.campaign,
                cartordering.forgotten_customer, cartordering.order_discount, cartordering.order_line_option, cartordering.order_line, cartordering.table_bill_payment_order, cartordering.table_bill_payment, cartordering.cash_reversal,
                cartordering.cash_collection_order, cartordering.cash_collection, cartordering.orders, cartordering.table_call, cartordering.table_join_request, cartordering.table_visit_person, cartordering.table_visit,
                cartordering.cart_line_option, cartordering.cart_line, cartordering.cart,
                vendormanagement.table_service, vendormanagement.cash_policy,
                vendormanagement.dining_table, vendormanagement.booking_closed_day, vendormanagement.booking_settings,
                vendormanagement.location_opening_hours, vendormanagement.location,
                vendormanagement.subscription_payment, vendormanagement.business_subscription,
                vendormanagement.vendor_staff_account, vendormanagement.business,
                catalog.option, catalog.option_group, catalog.product_image,
                catalog.menu_group_product, catalog.menu_group, catalog.product, reviews.platform_feedback, reviews.review_report, reviews.review_reply, reviews.review, reviews.restaurant_visit,
                booking.extra_offer, booking.booking_extra, booking.party_table, booking.party_extra, booking.party_request, booking.table_watch, booking.booking_reminder, booking.booking_day_summary, booking.reminders_switched_off, booking.booking_table, booking.booking_item_option, booking.booking_item, booking.booking,
                driveridentity.driver_support_request, notifications.notification, paymentscommission.driver_earning, paymentscommission.driver_payout_account, paymentscommission.driver_withdrawal,
                deliverydispatch.driver_online_session, deliverydispatch.delivery_assignment, deliverydispatch.delivery_offer,
                deliverydispatch.arrival_proof, deliverydispatch.delivery_task, notifications.device_token, notifications.order_ring,
                chat.conversation_event, chat.image_upload, chat.voice_upload, chat.participant_state, chat.message, chat.conversation,
                storefront.sent_news, storefront.news_switched_off, wishlist.item, referrals.event, referrals.reward, referrals.referral, referrals.invitation,
                referrals.reward_policy, referrals.unlock
            """));
        jdbc.update("update storefront.news_round set started_at = '2026-01-01T00:00:00Z', finished = true");
        jdbc.update("delete from promotions.feast where code is null");
        jdbc.update("update promotions.feast set starts_on = null, ends_on = null, confirmed_by = null, confirmed_at = null");
        jdbc.update("update promotions.promotion_settings set low_price_limit_minor_units = null, monthly_coupon_budget_minor_units = 100000, updated_by = null, updated_at = null");
        jdbc.update("""
            update promotions.coupon_gift_rule
            set enabled = false, amount_minor_units = null, minimum_order_minor_units = null, valid_days = null
            """);
    }

    public UUID feast(String code) {
        return jdbc.queryForObject("select id from promotions.feast where code = ?", UUID.class, code);
    }

    public void lowPriceLimit(long limitXof) {
        jdbc.update("update promotions.promotion_settings set low_price_limit_minor_units = ?", limitXof);
    }

    public void approvedAt(UUID businessId, Instant approvedAt) {
        jdbc.update("update vendormanagement.business set approved_at = ? where id = ?", java.sql.Timestamp.from(approvedAt), businessId);
    }

    public void publishedAt(UUID productId, Instant publishedAt) {
        jdbc.update("update catalog.product set created_at = ? where id = ?", java.sql.Timestamp.from(publishedAt), productId);
    }

    public UUID cart(UUID customerId, UUID businessId, UUID locationId, String status) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into cartordering.cart (id, customer_id, business_id, location_id, status, created_at, updated_at)
            values (?, ?, ?, ?, ?, now(), now())
            """, id, customerId, businessId, locationId, status);
        return id;
    }

    public UUID cartLine(UUID cartId, UUID businessId, UUID productId, int quantity, long unitPriceXof) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into cartordering.cart_line
                (id, cart_id, business_id, product_id, quantity, unit_price_minor_units, unit_price_currency,
                 created_at, updated_at)
            values (?, ?, ?, ?, ?, ?, 'XOF', now(), now())
            """, id, cartId, businessId, productId, quantity, unitPriceXof);
        return id;
    }

    public void cartLineOption(UUID cartLineId, UUID businessId, UUID optionId) {
        jdbc.update("""
            insert into cartordering.cart_line_option (id, cart_line_id, business_id, option_id)
            values (?, ?, ?, ?)
            """, UUID.randomUUID(), cartLineId, businessId, optionId);
    }

    public UUID order(UUID customerId, UUID businessId, UUID locationId, String reference, String status) {
        return orderWithTotal(customerId, businessId, locationId, reference, status, 6890, Instant.now());
    }

    public UUID orderWithTotal(
            UUID customerId, UUID businessId, UUID locationId, String reference, String status, long totalXof,
            Instant placedAt) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into cartordering.orders
                (id, customer_id, business_id, location_id, business_display_name, location_name, reference, status,
                 delivery_latitude, delivery_longitude, delivery_landmark, delivery_recipient_name,
                 delivery_recipient_phone, distance_meters, subtotal_minor_units, delivery_fee_minor_units,
                 commission_minor_units, driver_fee_minor_units, total_minor_units, currency, placed_at,
                 updated_at)
            values (?, ?, ?, ?, 'Chez Awa', 'Awa Hamdallaye', ?, ?, 12.6968, -8.0029, 'blue gate', 'Awa Traore',
                    '+22370000000', 6400, 5000, 1140, 750, 150, ?, 'XOF', ?, ?)
            """, id, customerId, businessId, locationId, reference, status, totalXof, Timestamp.from(placedAt),
            Timestamp.from(placedAt));
        return id;
    }

    public UUID deliveredOrderWithRider(
            UUID customerId, UUID businessId, UUID locationId, String reference, UUID driverId, Instant deliveredAt) {
        var orderId = orderWithTotal(
            customerId, businessId, locationId, reference, "DELIVERED", 6890, deliveredAt.minus(java.time.Duration.ofHours(1)));
        jdbc.update("update cartordering.orders set delivered_at = ?, paid_at = ? where id = ?",
            Timestamp.from(deliveredAt), Timestamp.from(deliveredAt.minus(java.time.Duration.ofHours(1))), orderId);
        jdbc.update("""
            insert into deliverydispatch.delivery_task (id, order_id, business_id, customer_id, order_reference, status, delivery_code,
              pickup_name, pickup_address, pickup_latitude, pickup_longitude, dropoff_landmark, dropoff_latitude, dropoff_longitude,
              item_count, delivery_distance_meters, delivery_fee_minor_units, driver_earning_minor_units, currency, created_at,
              updated_at, driver_id)
            values (?, ?, ?, ?, ?, 'DELIVERED', '1234', 'Chez Awa', 'Rue 1', 12.6, -8.0, 'Mosque', 12.6, -8.0, 1, 1000, 500, 400,
              'XOF', now(), now(), ?)
            """, UUID.randomUUID(), orderId, businessId, customerId, reference, driverId);
        return orderId;
    }

    public void ageTipsOfOrder(UUID orderId, java.time.Duration age) {
        jdbc.update("update paymentscommission.tip set created_at = created_at - make_interval(secs => ?) where order_id = ?",
            age.toSeconds(), orderId);
    }

    public void delivered(UUID orderId, Instant deliveredAt) {
        jdbc.update(
            "update cartordering.orders set status = 'DELIVERED', paid_at = ?, delivered_at = ? where id = ?",
            Timestamp.from(deliveredAt), Timestamp.from(deliveredAt), orderId);
    }

    public int seatsOf(UUID tableId) {
        return jdbc.queryForObject("select seats from vendormanagement.dining_table where id = ?", Integer.class, tableId);
    }

    public String orderStatus(UUID orderId) {
        return jdbc.queryForObject("select status from cartordering.orders where id = ?", String.class, orderId);
    }

    public String orderCancelReason(UUID orderId) {
        return jdbc.queryForObject("select cancel_reason from cartordering.orders where id = ?", String.class, orderId);
    }

    public UUID orderLine(UUID orderId, UUID businessId, UUID productId, int quantity, long unitPriceXof) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into cartordering.order_line
                (id, order_id, business_id, product_id, product_name, unit_price_minor_units, quantity,
                 line_total_minor_units, position)
            values (?, ?, ?, ?, 'Riz gras', ?, ?, ?, 0)
            """, id, orderId, businessId, productId, unitPriceXof, quantity, unitPriceXof * quantity);
        return id;
    }

    public void orderLineOption(UUID orderLineId, UUID businessId, UUID optionId) {
        jdbc.update("""
            insert into cartordering.order_line_option
                (id, order_line_id, business_id, option_id, option_name, price_delta_minor_units)
            values (?, ?, ?, ?, 'Large', 500)
            """, UUID.randomUUID(), orderLineId, businessId, optionId);
    }

    public UUID payment(UUID orderId, UUID customerId, UUID businessId, String status, String providerReference) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into paymentscommission.payment
                (id, order_id, customer_id, business_id, amount_minor_units, currency, status, provider,
                 provider_reference, created_at, updated_at)
            values (?, ?, ?, ?, 6890, 'XOF', ?, 'STRIPE', ?, now(), now())
            """, id, orderId, customerId, businessId, status, providerReference);
        return id;
    }

    public void setPaymentUpdatedAt(UUID paymentId, Instant updatedAt) {
        jdbc.update("update paymentscommission.payment set updated_at = ? where id = ?",
            Timestamp.from(updatedAt), paymentId);
    }

    public void setPaymentRefundReference(UUID paymentId, String refundReference) {
        jdbc.update("update paymentscommission.payment set refund_reference = ? where id = ?",
            refundReference, paymentId);
    }

    public void setPaymentCreatedAt(UUID paymentId, Instant createdAt) {
        jdbc.update("update paymentscommission.payment set created_at = ? where id = ?",
            Timestamp.from(createdAt), paymentId);
    }

    public void setOrderPaidAt(UUID orderId, Instant paidAt) {
        jdbc.update("update cartordering.orders set paid_at = ? where id = ?", Timestamp.from(paidAt), orderId);
    }

    public int deliveryTasks() {
        return count("deliverydispatch.delivery_task");
    }

    public int count(String table) {
        return jdbc.queryForObject("select count(*) from " + table, Integer.class);
    }

    public Instant orderPaidAt(UUID orderId) {
        var paidAt = jdbc.queryForObject("select paid_at from cartordering.orders where id = ?", Timestamp.class, orderId);
        return paidAt == null ? null : paidAt.toInstant();
    }

    public Instant orderDeliveredAt(UUID orderId) {
        var timestamp = jdbc.queryForObject(
            "select delivered_at from cartordering.orders where id = ?", Timestamp.class, orderId);
        return timestamp == null ? null : timestamp.toInstant();
    }

    public int paymentRefundAttempt(UUID paymentId) {
        var attempt = jdbc.queryForObject(
            "select refund_attempt from paymentscommission.payment where id = ?", Integer.class, paymentId);
        return attempt == null ? 0 : attempt;
    }

    public void setPaymentStatus(UUID paymentId, String status) {
        jdbc.update("update paymentscommission.payment set status = ? where id = ?", status, paymentId);
    }

    public void setOrderStatus(UUID orderId, String status) {
        jdbc.update("update cartordering.orders set status = ? where id = ?", status, orderId);
    }

    public void setOrderStatusReason(UUID orderId, String reason) {
        jdbc.update("update cartordering.orders set status_reason = ? where id = ?", reason, orderId);
    }

    public void setOrderAcceptedAt(UUID orderId, Instant acceptedAt) {
        jdbc.update("update cartordering.orders set accepted_at = ? where id = ?", Timestamp.from(acceptedAt), orderId);
    }

    public void setOrderPreparationMinutes(UUID orderId, int minutes) {
        jdbc.update("update cartordering.orders set preparation_minutes = ? where id = ?", minutes, orderId);
    }

    public int assignmentCount(UUID deliveryTaskId) {
        return jdbc.queryForObject(
            "select count(*) from deliverydispatch.delivery_assignment where delivery_task_id = ?",
            Integer.class, deliveryTaskId);
    }

    public int earningCount(UUID deliveryTaskId) {
        return jdbc.queryForObject(
            "select count(*) from paymentscommission.driver_earning where delivery_task_id = ?",
            Integer.class, deliveryTaskId);
    }

    public int webhookEventCount() {
        var count = jdbc.queryForObject("select count(*) from paymentscommission.payment_webhook_event", Integer.class);
        return count == null ? 0 : count;
    }

    public String webhookEventOutcome(String providerEventId) {
        return jdbc.queryForObject(
            "select outcome from paymentscommission.payment_webhook_event where provider_event_id = ?",
            String.class, providerEventId);
    }

    public UUID business(String displayName, String status) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into vendormanagement.business
                (id, legal_name, display_name, status, business_type, created_at, updated_at,
                 business_phone_number, business_email, logo_url)
            values (?, ?, ?, ?, 'RESTAURANT', now(), now(), '+22370000000', 'seed@amansi.test',
                    'https://img.test/logo.png')
            """, id, displayName + " Ltd", displayName, status);
        return id;
    }

    public void subscription(UUID businessId, Instant dueAt) {
        jdbc.update("""
            insert into vendormanagement.business_subscription
                (business_id, monthly_fee_minor_units, currency, due_at, suspended_for_non_payment, created_at, updated_at)
            values (?, 10000, 'XOF', ?, false, now(), now())
            """, businessId, Timestamp.from(dueAt));
    }

    public void forgetPaymentReferenceKeys(UUID businessId) {
        jdbc.update("update vendormanagement.subscription_payment set reference_key = null where business_id = ?", businessId);
    }

    public int auditEntries(String action, UUID resourceId) {
        return jdbc.queryForObject(
            "select count(*) from platformadmin.audit_log where action = ? and resource_id = ?",
            Integer.class, action, resourceId.toString());
    }

    public String businessStatus(UUID businessId) {
        return jdbc.queryForObject("select status from vendormanagement.business where id = ?", String.class, businessId);
    }

    public UUID review(UUID businessId, UUID locationId, UUID customerId, String reviewerName, int rating, String comment) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into reviews.review
                (id, business_id, location_id, customer_id, order_id, reviewer_name, rating, comment, created_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, now())
            """, id, businessId, locationId, customerId, UUID.randomUUID(), reviewerName, rating, comment);
        return id;
    }

    public void bookingCapacity(UUID locationId, int capacityPerSlot) {
        jdbc.update("update vendormanagement.location set booking_capacity_per_slot = ? where id = ?", capacityPerSlot, locationId);
    }

    public UUID diningTable(UUID businessId, UUID locationId, int number, boolean active) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into vendormanagement.dining_table (id, business_id, location_id, number, seats, active, code)
            values (?, ?, ?, ?, 4, ?, ?)
            """, id, businessId, locationId, number, active, TableCode.random().value());
        return id;
    }

    public String tableCode(UUID tableId) {
        return jdbc.queryForObject("select code from vendormanagement.dining_table where id = ?", String.class, tableId);
    }

    public void ordersAtTheTable(UUID businessId, UUID locationId) {
        jdbc.update(
            "insert into vendormanagement.table_service (location_id, business_id, ordering_enabled) values (?, ?, true)",
            locationId, businessId);
    }

    public void bookingsSwitchedOff(UUID businessId, UUID locationId) {
        jdbc.update("""
            insert into vendormanagement.booking_settings
                (location_id, business_id, accepts_bookings, visit_minutes, min_notice_hours, largest_party)
            values (?, ?, false, 120, 2, 20)
            """, locationId, businessId);
    }

    public UUID booking(
            UUID customerId, UUID businessId, UUID locationId, Instant startsAt, int partySize, String status) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into booking.booking
                (id, customer_id, business_id, location_id, business_display_name, location_name, starts_at, slot_start,
                 party_size, occasion, contact_phone, status, created_at, updated_at)
            values (?, ?, ?, ?, 'Seeded Restaurant', 'Seeded Location', ?, ?, ?, 'DINNER', '+22370000009', ?, now(), now())
            """, id, customerId, businessId, locationId, java.sql.Timestamp.from(startsAt),
            java.sql.Timestamp.from(com.amansi.booking.domain.BookingSlot.containing(startsAt, java.time.ZoneOffset.UTC).start()), partySize, status);
        return id;
    }

    public void pastVisit(UUID customerId, UUID businessId, UUID locationId, Instant startsAt, String attendance) {
        var id = booking(customerId, businessId, locationId, startsAt, 2, "ACCEPTED");
        jdbc.update(
            "update booking.booking set attendance = ?, attendance_marked_at = starts_at, attendance_marked_by = ? where id = ?",
            attendance, UUID.randomUUID(), id);
    }

    public void holdTable(UUID bookingId, UUID businessId, UUID tableId, String startsAt, String endsAt) {
        jdbc.update(
            """
            insert into booking.booking_table (booking_id, table_id, business_id, starts_at, ends_at)
            values (?, ?, ?, ?::timestamptz, ?::timestamptz)
            """,
            bookingId, tableId, businessId, startsAt, endsAt);
    }

    public void requestedAt(UUID bookingId, Instant requestedAt) {
        jdbc.update(
            "update booking.booking set requested_at = ? where id = ?", java.sql.Timestamp.from(requestedAt), bookingId);
    }

    public void bookingAcceptedAt(UUID bookingId, Instant acceptedAt) {
        jdbc.update(
            "update booking.booking set status = 'ACCEPTED', responded_at = ? where id = ?",
            java.sql.Timestamp.from(acceptedAt), bookingId);
    }

    public void moveBooking(UUID bookingId, Instant startsAt) {
        jdbc.update("update booking.booking set starts_at = ? where id = ?", java.sql.Timestamp.from(startsAt), bookingId);
    }

    public void setBookingStatus(UUID bookingId, String status) {
        jdbc.update("update booking.booking set status = ? where id = ?", status, bookingId);
    }

    public void hideBookingFromCustomer(UUID bookingId) {
        jdbc.update("update booking.booking set hidden_by_customer = true where id = ?", bookingId);
    }

    public String bookingStatus(UUID bookingId) {
        return jdbc.queryForObject("select status from booking.booking where id = ?", String.class, bookingId);
    }

    public void coverImage(UUID businessId, String url) {
        jdbc.update("update vendormanagement.business set cover_image_url = ? where id = ?", url, businessId);
    }

    public UUID location(UUID businessId, String name, double latitude, double longitude, String status, int radiusMeters) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into vendormanagement.location
                (id, business_id, name, latitude, longitude, status, delivery_radius_meters, created_at,
                 city, province, address)
            values (?, ?, ?, ?, ?, ?, ?, now(), 'Bamako', 'Bamako', 'Rue 1')
            """, id, businessId, name, latitude, longitude, status, radiusMeters);
        return id;
    }

    public void hours(UUID locationId, UUID businessId, DayOfWeek day, String opens, String closes) {
        jdbc.update("""
            insert into vendormanagement.location_opening_hours
                (location_id, business_id, day_of_week, opens_at, closes_at)
            values (?, ?, ?, ?, ?)
            """, locationId, businessId, day.name(), LocalTime.parse(opens), LocalTime.parse(closes));
    }

    public void hoursEveryDay(UUID locationId, UUID businessId, String opens, String closes) {
        for (DayOfWeek day : DayOfWeek.values()) {
            hours(locationId, businessId, day, opens, closes);
        }
    }

    public UUID customer(String name) {
        var id = UUID.randomUUID();
        jdbc.update("insert into customeridentity.customer_account (id, name) values (?, ?)", id, name);
        return id;
    }

    public UUID staffAccount(UUID businessId) {
        return staffAccount(businessId, "OWNER");
    }

    public UUID staffAccount(UUID businessId, String role) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into vendormanagement.vendor_staff_account
                (id, business_id, phone_number, role, location_scope_type, created_at, active,
                 must_change_password, removed)
            values (?, ?, ?, ?, 'ALL', now(), true, false, false)
            """, id, businessId, "+22399" + String.format("%06d", STAFF_PHONE_SEQUENCE.incrementAndGet()), role);
        return id;
    }

    public UUID staffAccountWithPassword(UUID businessId, String role, String phoneNumber, String passwordHash) {
        var id = staffAccount(businessId, role);
        jdbc.update(
            "update vendormanagement.vendor_staff_account set phone_number = ?, password_hash = ? where id = ?",
            phoneNumber, passwordHash, id);
        return id;
    }

    public void linkCategory(UUID businessId, UUID categoryId) {
        jdbc.update(
            "insert into vendormanagement.business_category (business_id, category_id, is_primary) values (?, ?, false)",
            businessId, categoryId);
    }

    public UUID category(String name, String status) {
        return category(name, status, 1);
    }

    public UUID category(String name, String status, int displayOrder) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into platformadmin.product_category (id, name, display_order, status, created_at)
            values (?, ?, ?, ?, now())
            """, id, name + "-" + id, displayOrder, status);
        return id;
    }

    public UUID product(UUID businessId, UUID categoryId, String name, long priceXof, String status) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into catalog.product
                (id, business_id, category_id, name, description, base_price_minor_units,
                 base_price_currency, status, created_at)
            values (?, ?, ?, ?, ?, ?, 'XOF', ?, now())
            """, id, businessId, categoryId, name, name + " description", priceXof, status);
        return id;
    }

    public UUID optionGroup(UUID businessId, UUID productId, String name, boolean required, int min, int max, int order) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into catalog.option_group
                (id, business_id, product_id, name, required, min_selections, max_selections, display_order)
            values (?, ?, ?, ?, ?, ?, ?, ?)
            """, id, businessId, productId, name, required, min, max, order);
        return id;
    }

    public UUID option(UUID businessId, UUID optionGroupId, String name, long deltaXof, int order) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into catalog.option
                (id, business_id, option_group_id, name, price_delta_minor_units, price_delta_currency, display_order)
            values (?, ?, ?, ?, ?, 'XOF', ?)
            """, id, businessId, optionGroupId, name, deltaXof, order);
        return id;
    }

    public void image(UUID businessId, UUID productId, String url, int position) {
        jdbc.update("""
            insert into catalog.product_image (id, business_id, product_id, url, position)
            values (?, ?, ?, ?, ?)
            """, UUID.randomUUID(), businessId, productId, url, position);
    }

    public UUID menuGroup(UUID businessId, String name, int order) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into catalog.menu_group (id, business_id, name, display_order, created_at)
            values (?, ?, ?, ?, now())
            """, id, businessId, name, order);
        return id;
    }

    public void menuGroupProduct(UUID businessId, UUID menuGroupId, UUID productId) {
        jdbc.update("""
            insert into catalog.menu_group_product (id, business_id, menu_group_id, product_id)
            values (?, ?, ?, ?)
            """, UUID.randomUUID(), businessId, menuGroupId, productId);
    }

    public void setProductPrice(UUID productId, long priceXof) {
        jdbc.update("update catalog.product set base_price_minor_units = ? where id = ?", priceXof, productId);
    }

    public void setProductStatus(UUID productId, String status) {
        jdbc.update("update catalog.product set status = ? where id = ?", status, productId);
    }

    public void setLocationStatus(UUID locationId, String status) {
        jdbc.update("update vendormanagement.location set status = ? where id = ?", status, locationId);
    }

    public void setBusinessStatus(UUID businessId, String status) {
        jdbc.update("update vendormanagement.business set status = ? where id = ?", status, businessId);
    }

    public void setOrderPlacedAt(UUID orderId, Instant placedAt) {
        jdbc.update("update cartordering.orders set placed_at = ? where id = ?", Timestamp.from(placedAt), orderId);
    }

    public UUID orderIdByReference(String reference) {
        return jdbc.queryForObject("select id from cartordering.orders where reference = ?", UUID.class, reference);
    }

    public void markOrderPaid(UUID orderId, Instant paidAt) {
        jdbc.update("update cartordering.orders set status = 'PLACED', paid_at = ? where id = ?",
            Timestamp.from(paidAt), orderId);
    }

    public int activeCartCount(UUID customerId) {
        var count = jdbc.queryForObject(
            "select count(*) from cartordering.cart where customer_id = ? and status = 'ACTIVE'", Integer.class, customerId);
        return count == null ? 0 : count;
    }

    public UUID paidOrder(
            UUID customerId, UUID businessId, UUID locationId, String businessName, String reference, String status,
            Instant paidAt, long subtotal, long deliveryFee, long commission) {
        var id = orderWithTotal(
            customerId, businessId, locationId, reference, status, subtotal + deliveryFee + commission,
            paidAt.minusSeconds(60));
        jdbc.update("""
            update cartordering.orders
            set business_display_name = ?, subtotal_minor_units = ?, delivery_fee_minor_units = ?,
                commission_minor_units = ?, paid_at = ?
            where id = ?
            """, businessName, subtotal, deliveryFee, commission, Timestamp.from(paidAt), id);
        return id;
    }

    public UUID capturedPayment(
            UUID orderId, UUID customerId, UUID businessId, String status, String providerReference, long amount,
            Instant capturedAt, Instant refundedAt) {
        var id = payment(orderId, customerId, businessId, status, providerReference);
        jdbc.update("""
            update paymentscommission.payment set amount_minor_units = ?, captured_at = ?, refunded_at = ?
            where id = ?
            """, amount, Timestamp.from(capturedAt), refundedAt == null ? null : Timestamp.from(refundedAt), id);
        return id;
    }

    public UUID customerWithPhone() {
        var id = UUID.randomUUID();
        jdbc.update(
            "insert into customeridentity.customer_account (id, phone_number, phone_verified) values (?, ?, true)",
            id, "+2237" + String.format("%07d", STAFF_PHONE_SEQUENCE.incrementAndGet()));
        return id;
    }
}
