package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.SessionSlot;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.SessionReplacedException;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class SingleDeviceSessionIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired
    TokenService tokenService;

    @Test
    void aSecondLoginEndsTheFirstDevicesAccessAndRefreshTokens() {
        var accountId = UUID.randomUUID();
        var firstDevice = tokenService.issueTokenPair(accountId, ActorType.DRIVER);
        assertThat(tokenService.validateAccessToken(firstDevice.accessToken(), ActorType.DRIVER, TokenPurpose.ACCESS)
            .accountId()).isEqualTo(accountId);

        var secondDevice = tokenService.issueTokenPair(accountId, ActorType.DRIVER);

        assertThatThrownBy(() -> tokenService.validateAccessToken(
                firstDevice.accessToken(), ActorType.DRIVER, TokenPurpose.ACCESS))
            .isInstanceOf(SessionReplacedException.class);
        assertThatThrownBy(() -> tokenService.rotateRefreshToken(firstDevice.refreshToken(), ActorType.DRIVER))
            .isInstanceOf(SessionReplacedException.class);
        assertThat(tokenService.validateAccessToken(secondDevice.accessToken(), ActorType.DRIVER, TokenPurpose.ACCESS)
            .accountId()).isEqualTo(accountId);
    }

    @Test
    void refreshingKeepsTheSameSessionAlive() {
        var accountId = UUID.randomUUID();
        var login = tokenService.issueTokenPair(accountId, ActorType.CUSTOMER);

        var refreshed = tokenService.rotateRefreshToken(login.refreshToken(), ActorType.CUSTOMER);

        assertThat(tokenService.validateAccessToken(refreshed.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS)
            .accountId()).isEqualTo(accountId);
        assertThat(tokenService.validateAccessToken(login.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS)
            .accountId()).isEqualTo(accountId);
    }

    @Test
    void aRefreshTokenCanOnlyBeUsedOnce() {
        var login = tokenService.issueTokenPair(UUID.randomUUID(), ActorType.CUSTOMER);
        tokenService.rotateRefreshToken(login.refreshToken(), ActorType.CUSTOMER);

        assertThatThrownBy(() -> tokenService.rotateRefreshToken(login.refreshToken(), ActorType.CUSTOMER))
            .isInstanceOf(com.amansi.platform.api.InvalidCredentialsException.class);
    }

    @Test
    void revokingTheSessionEndsEveryTokenOfTheAccount() {
        var accountId = UUID.randomUUID();
        var login = tokenService.issueTokenPair(accountId, ActorType.CUSTOMER);

        tokenService.revokeSessions(accountId, ActorType.CUSTOMER);

        assertThatThrownBy(() -> tokenService.validateAccessToken(
                login.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS))
            .isInstanceOf(SessionReplacedException.class);
        assertThatThrownBy(() -> tokenService.rotateRefreshToken(login.refreshToken(), ActorType.CUSTOMER))
            .isInstanceOf(SessionReplacedException.class);
    }

    @Test
    void onlyARestaurantAccountMayOpenASecondSessionOnAPhone() {
        for (var actorType : List.of(ActorType.CUSTOMER, ActorType.DRIVER, ActorType.PLATFORM_ADMIN)) {
            assertThatThrownBy(() -> tokenService.issueTokenPair(UUID.randomUUID(), actorType, SessionSlot.PHONE))
                .isInstanceOf(IllegalArgumentException.class);
        }
    }

    @Test
    void revokingARestaurantAccountEndsThePhoneAndTheBrowser() {
        var accountId = UUID.randomUUID();
        var browser = tokenService.issueTokenPair(accountId, ActorType.VENDOR_STAFF);
        var phone = tokenService.issueTokenPair(accountId, ActorType.VENDOR_STAFF, SessionSlot.PHONE);

        tokenService.revokeSessions(accountId, ActorType.VENDOR_STAFF);

        for (var session : List.of(browser, phone)) {
            assertThatThrownBy(() -> tokenService.validateAccessToken(
                    session.accessToken(), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS))
                .isInstanceOf(SessionReplacedException.class);
        }
    }

    @Test
    void sessionsOfDifferentActorTypesWithTheSameIdDoNotCollide() {
        var accountId = UUID.randomUUID();
        var customer = tokenService.issueTokenPair(accountId, ActorType.CUSTOMER);

        tokenService.issueTokenPair(accountId, ActorType.DRIVER);

        assertThat(tokenService.validateAccessToken(customer.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS)
            .accountId()).isEqualTo(accountId);
    }
}
