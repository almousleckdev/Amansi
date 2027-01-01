package com.amansi.promotions.application;

import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.promotions.domain.Campaign;
import com.amansi.promotions.domain.CampaignRepository;
import com.amansi.promotions.domain.CouponGiftRepository;
import com.amansi.promotions.domain.GiftCandidate;
import com.amansi.promotions.domain.GiftReason;
import com.amansi.promotions.domain.GiftRule;
import com.amansi.promotions.domain.GiftSettingsRepository;
import com.amansi.promotions.domain.OfferWindow;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Stream;

@Component
class GiftCandidates {

    private static final Duration AWAY = Duration.ofDays(30);

    private final CouponGiftRepository gifts;
    private final GiftSettingsRepository settings;
    private final CampaignRepository campaigns;
    private final CustomerOrderHistory orders;
    private final CustomerProfileService customers;

    GiftCandidates(
            CouponGiftRepository gifts, GiftSettingsRepository settings, @Qualifier("adminCampaignRepository") CampaignRepository campaigns,
            CustomerOrderHistory orders, CustomerProfileService customers) {
        this.gifts = gifts;
        this.settings = settings;
        this.campaigns = campaigns;
        this.orders = orders;
        this.customers = customers;
    }

    List<GiftCandidate> of(UUID customerId, Instant now) {
        var rules = settings.rules().stream().filter(GiftRule::enabled).toList();
        var giving = campaigns.liveWithCoupon(now);
        if (rules.isEmpty() && giving.isEmpty() || !hasConfirmedPhone(customerId) || orders.hasPaidOrderInProgress(customerId)) {
            return List.of();
        }
        var lastDelivered = orders.lastDeliveredAt(customerId).orElse(null);
        var received = gifts.campaignsGivenTo(customerId);
        return Stream.concat(
            rules.stream().filter(rule -> isDue(rule, customerId, lastDelivered, now)).map(rule -> candidateOf(rule, now)),
            giving.stream().filter(campaign -> !received.contains(campaign.id())).map(campaign -> candidateOf(campaign, now))).toList();
    }

    private boolean hasConfirmedPhone(UUID customerId) {
        return customers.standingOf(customerId).filter(standing -> standing.active() && standing.phoneNumber() != null).isPresent();
    }

    private boolean isDue(GiftRule rule, UUID customerId, @Nullable Instant lastDelivered, Instant now) {
        if (rule.reason() == GiftReason.WELCOME) {
            return lastDelivered == null && !gifts.hasWelcome(customerId);
        }
        return lastDelivered != null && !lastDelivered.isAfter(now.minus(AWAY)) && !gifts.hasReturnSince(customerId, lastDelivered);
    }

    private static GiftCandidate candidateOf(GiftRule rule, Instant now) {
        var until = now.plus(Duration.ofDays(Objects.requireNonNull(rule.validDays())));
        return new GiftCandidate(rule.reason(), Objects.requireNonNull(rule.terms()), new OfferWindow(now, until), null, null, null);
    }

    private static GiftCandidate candidateOf(Campaign campaign, Instant now) {
        var details = campaign.details();
        return new GiftCandidate(
            GiftReason.CAMPAIGN, Objects.requireNonNull(details.coupon()), new OfferWindow(now, details.window().until()), campaign.id(),
            details.headline(), details.budget());
    }
}
