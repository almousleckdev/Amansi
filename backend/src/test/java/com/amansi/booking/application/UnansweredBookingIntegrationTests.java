package com.amansi.booking.application;

import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.testsupport.AccountInbox;
import com.amansi.testsupport.MutableClock;
import com.amansi.testsupport.MutableClockConfiguration;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import java.util.concurrent.Executors;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@Import(MutableClockConfiguration.class)
class UnansweredBookingIntegrationTests extends PostgresIntegrationTest {

    private static final Instant NOW = MutableClockConfiguration.START;

    @Autowired
    UnansweredBookingService unanswered;

    @Autowired
    AccountNotificationService notifications;

    @Autowired
    MutableClock clock;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    UUID customer;

    @BeforeEach
    void reset() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        clock.advance(Duration.between(clock.instant(), NOW));
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        customer = UUID.randomUUID();
    }

    private UUID requestFor(Duration ahead) {
        var id = seed.booking(customer, business, location, NOW.plus(ahead), 2, "PENDING");
        seed.requestedAt(id, NOW);
        return id;
    }

    private AccountInbox inboxOf(UUID account) {
        return new AccountInbox(notifications, account);
    }

    private void after(Duration waited) {
        clock.advance(Duration.between(clock.instant(), NOW.plus(waited)));
        unanswered.followUp();
    }

    @Test
    void aRequestClosesTwentyFourHoursAfterItWasMade() {
        var booking = requestFor(Duration.ofDays(5));

        after(Duration.ofHours(24).minusSeconds(1));
        assertThat(seed.bookingStatus(booking)).isEqualTo("PENDING");
        after(Duration.ofHours(24));

        assertThat(seed.bookingStatus(booking)).isEqualTo("DECLINED");
        assertThat(inboxOf(customer).whenAtLeast(1)).singleElement().satisfies(notification ->
            assertThat(notification.type()).isEqualTo(NotificationType.BOOKING_UNANSWERED));
    }

    @Test
    void aRequestClosesOneHourBeforeTheBookedTime() {
        var booking = requestFor(Duration.ofHours(5));

        after(Duration.ofHours(4).minusSeconds(1));
        assertThat(seed.bookingStatus(booking)).isEqualTo("PENDING");
        after(Duration.ofHours(4));

        assertThat(seed.bookingStatus(booking)).isEqualTo("DECLINED");
    }

    @Test
    void theRestaurantIsRemindedOnceAfterOneHour() {
        requestFor(Duration.ofDays(5));

        after(Duration.ofHours(1).minusSeconds(1));
        after(Duration.ofHours(1));
        after(Duration.ofHours(2));

        assertThat(inboxOf(business).whenAtLeast(1)).singleElement().satisfies(notification ->
            assertThat(notification.type()).isEqualTo(NotificationType.BOOKING_STILL_WAITING));
        assertThat(inboxOf(business).typesAfterAPause()).hasSize(1);
    }

    @Test
    void twoServersCloseARequestOnlyOnce() throws Exception {
        requestFor(Duration.ofDays(5));
        clock.advance(Duration.ofHours(30));

        try (var servers = Executors.newFixedThreadPool(4)) {
            var runs = IntStream.range(0, 4).mapToObj(run -> servers.submit(unanswered::followUp)).toList();
            for (var run : runs) {
                run.get();
            }
        }

        assertThat(inboxOf(customer).whenAtLeast(1)).hasSize(1);
        assertThat(inboxOf(customer).typesAfterAPause()).hasSize(1);
    }

    @Test
    void anAnsweredRequestIsLeftAlone() {
        var accepted = requestFor(Duration.ofDays(5));
        seed.setBookingStatus(accepted, "ACCEPTED");

        after(Duration.ofHours(30));

        assertThat(seed.bookingStatus(accepted)).isEqualTo("ACCEPTED");
        assertThat(inboxOf(customer).typesAfterAPause()).isEmpty();
        assertThat(inboxOf(business).types()).isEmpty();
    }

    @Test
    void aRequestWhoseTimeHasPassedClosesWithoutTellingAnyone() {
        var old = requestFor(Duration.ofHours(-48));

        after(Duration.ofHours(1));

        assertThat(seed.bookingStatus(old)).isEqualTo("DECLINED");
        assertThat(inboxOf(customer).typesAfterAPause()).isEmpty();
    }
}
