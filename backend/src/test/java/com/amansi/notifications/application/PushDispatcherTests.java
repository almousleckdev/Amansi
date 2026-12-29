package com.amansi.notifications.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.notifications.domain.DeviceToken;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationRepository;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.testsupport.InMemoryDeviceTokenRepository;
import com.amansi.testsupport.RecordingPushSender;
import com.amansi.testsupport.SentPush;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class PushDispatcherTests {

    private static final Instant NOW = Instant.parse("2026-10-07T12:00:00Z");

    private final InMemoryDeviceTokenRepository tokens = new InMemoryDeviceTokenRepository();
    private final NotificationRepository notifications = mock(NotificationRepository.class);
    private final TokenService sessions = mock(TokenService.class);
    private long unreadChats;
    private final RecordingPushSender sender = new RecordingPushSender();
    private final PushDispatcher dispatcher = new PushDispatcher(
        tokens, new PushMessageCatalog(), sender, new UnreadCounter(notifications, accountId -> unreadChats), sessions);
    private final UUID account = UUID.randomUUID();

    private Notification notification() {
        return Notification.create(account, NotificationType.ORDER_ACCEPTED, Map.of(), NOW);
    }

    @BeforeEach
    void registerADevice() {
        tokens.replace(new DeviceToken(account, null, "token-1", PushPlatform.ANDROID, "en", NOW));
    }

    @Test
    void aRegisteredDeviceReceivesTheNotificationInItsOwnLanguage() {
        dispatcher.push(notification());

        assertThat(sender.sent()).singleElement().satisfies(sent -> {
            assertThat(sent.token()).isEqualTo("token-1");
            assertThat(sent.message().title()).isEqualTo("Order accepted");
        });
    }

    @Test
    void aDeviceIsAlertedOnlyWhileItsLoginIsTheCurrentOne() {
        tokens.replace(new DeviceToken(account, UUID.randomUUID(), "PHONE.1", "phone", PushPlatform.ANDROID, "fr", NOW));
        dispatcher.push(notification());
        assertThat(sender.sent()).isEmpty();

        when(sessions.isCurrentSession(account, ActorType.VENDOR_STAFF, "PHONE.1")).thenReturn(true);
        dispatcher.push(notification());
        assertThat(sender.sent()).singleElement().satisfies(sent -> assertThat(sent.token()).isEqualTo("phone"));
    }

    @Test
    void anOrderIsStillAnnouncedWhenTheLoginCannotBeChecked() {
        tokens.replace(new DeviceToken(account, UUID.randomUUID(), "PHONE.1", "phone", PushPlatform.ANDROID, "fr", NOW));
        when(sessions.isCurrentSession(account, ActorType.VENDOR_STAFF, "PHONE.1")).thenThrow(new IllegalStateException("redis down"));

        dispatcher.push(notification());

        assertThat(sender.sent()).singleElement().satisfies(sent -> assertThat(sent.token()).isEqualTo("phone"));
    }

    @Test
    void anIphoneIsToldHowManyThingsAreUnread() {
        tokens.replace(new DeviceToken(account, null, "iphone", PushPlatform.IOS, "en", NOW));
        when(notifications.unreadCountOf(account)).thenReturn(2L);
        unreadChats = 1;

        dispatcher.push(notification());

        assertThat(sender.sent()).filteredOn(sent -> sent.platform() == PushPlatform.IOS).singleElement()
            .satisfies(sent -> assertThat(sent.message().unread()).isEqualTo(3));
    }

    @Test
    void aFailingCountNeverStopsThePush() {
        tokens.replace(new DeviceToken(account, null, "iphone", PushPlatform.IOS, "en", NOW));
        when(notifications.unreadCountOf(account)).thenThrow(new IllegalStateException("database down"));

        dispatcher.push(notification());

        assertThat(sender.sent()).filteredOn(sent -> sent.platform() == PushPlatform.IOS).singleElement()
            .satisfies(sent -> assertThat(sent.message().unread()).isNull());
    }

    @Test
    void everyStaffMemberLoggedInForABusinessReceivesItsNotification() {
        var business = UUID.randomUUID();
        var owner = UUID.randomUUID();
        var cashier = UUID.randomUUID();
        var otherBusinessStaff = UUID.randomUUID();
        tokens.replace(new DeviceToken(owner, business, "owner-browser", PushPlatform.WEB, "en", NOW));
        tokens.replace(new DeviceToken(cashier, business, "cashier-browser", PushPlatform.WEB, "en", NOW));
        tokens.replace(new DeviceToken(otherBusinessStaff, UUID.randomUUID(), "other-browser", PushPlatform.WEB, "en", NOW));

        dispatcher.push(Notification.create(business, NotificationType.NEW_ORDER, Map.of(), NOW));

        assertThat(sender.sent()).extracting(SentPush::token).containsExactlyInAnyOrder("owner-browser", "cashier-browser");
        assertThat(sender.sent()).allSatisfy(sent -> assertThat(sent.platform()).isEqualTo(PushPlatform.WEB));
    }

    @Test
    void oneDeadBrowserDoesNotStopTheOthers() {
        var business = UUID.randomUUID();
        tokens.replace(new DeviceToken(UUID.randomUUID(), business, "a", PushPlatform.WEB, "en", NOW));
        tokens.replace(new DeviceToken(UUID.randomUUID(), business, "b", PushPlatform.WEB, "en", NOW));
        sender.answerWith(PushOutcome.TOKEN_INVALID);

        dispatcher.push(Notification.create(business, NotificationType.NEW_ORDER, Map.of(), NOW));

        assertThat(sender.sent()).hasSize(2);
        assertThat(tokens.findByRecipient(business)).isEmpty();
    }

    @Test
    void anAccountWithoutADeviceSendsNothing() {
        dispatcher.push(Notification.create(UUID.randomUUID(), NotificationType.ORDER_ACCEPTED, Map.of(), NOW));

        assertThat(sender.sent()).isEmpty();
    }

    @Test
    void aTokenFirebaseSaysIsDeadIsForgotten() {
        sender.answerWith(PushOutcome.TOKEN_INVALID);

        dispatcher.push(notification());

        assertThat(tokens.findByRecipient(account)).isEmpty();
    }

    @Test
    void aTemporaryFailureKeepsTheToken() {
        sender.answerWith(PushOutcome.FAILED);

        dispatcher.push(notification());

        assertThat(tokens.findByRecipient(account)).hasSize(1);
    }

    @Test
    void aSenderThatThrowsNeverBreaksTheCaller() {
        sender.failWith(new IllegalStateException("network down"));

        assertThatCode(() -> dispatcher.push(notification())).doesNotThrowAnyException();
        assertThat(tokens.findByRecipient(account)).hasSize(1);
    }
}
