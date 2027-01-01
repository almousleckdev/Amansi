package com.amansi.promotions.application;

import com.amansi.promotions.domain.BudgetMonth;
import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.CouponBudget;
import com.amansi.promotions.domain.CouponGift;
import com.amansi.promotions.domain.CouponGiftRepository;
import com.amansi.promotions.domain.CouponView;
import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.DiscountTerms;
import com.amansi.promotions.domain.GiftCandidate;
import com.amansi.promotions.domain.GiftOrigin;
import com.amansi.promotions.domain.GiftSettingsRepository;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.util.Optional;
import java.util.UUID;

@Service
public class CouponGiftService {

    private static final String CODE_PREFIX = "NA";

    private final CouponGiftRepository gifts;
    private final GiftSettingsRepository settings;
    private final GiftCandidates candidates;
    private final PersonalCouponIssuer issuer;
    private final TransactionTemplate transaction;
    private final Clock clock;

    CouponGiftService(
            CouponGiftRepository gifts, GiftSettingsRepository settings, GiftCandidates candidates, PersonalCouponIssuer issuer,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, Clock clock) {
        this.gifts = gifts;
        this.settings = settings;
        this.candidates = candidates;
        this.issuer = issuer;
        this.transaction = transaction;
        this.clock = clock;
    }

    public Optional<CustomerCoupon> giveTodaysCoupon(UUID customerId) {
        var now = clock.instant();
        if (giftFor(customerId, now).isEmpty()) {
            return Optional.empty();
        }
        return transaction.execute(status -> {
            gifts.lockBudget();
            return giftFor(customerId, now).map(chosen -> give(customerId, chosen, now));
        });
    }

    private Optional<GiftCandidate> giftFor(UUID customerId, Instant now) {
        if (gifts.hasGiftOn(customerId, dayOf(now))) {
            return Optional.empty();
        }
        var due = candidates.of(customerId, now);
        if (due.isEmpty()) {
            return Optional.empty();
        }
        var month = BudgetMonth.at(now, BookingLocationQueryService.operatingZone());
        var monthly = new CouponBudget(settings.monthlyBudget(), gifts.usageIn(month, now).committed());
        return due.stream()
            .filter(candidate -> monthly.covers(candidate.terms().amount()) && campaignCovers(candidate, now))
            .findFirst();
    }

    private boolean campaignCovers(GiftCandidate candidate, Instant now) {
        return candidate.campaignId() == null || candidate.campaignBudget() == null
            || new CouponBudget(candidate.campaignBudget(), gifts.committedToCampaign(candidate.campaignId(), now))
                .covers(candidate.terms().amount());
    }

    private CustomerCoupon give(UUID customerId, GiftCandidate chosen, Instant now) {
        var amount = chosen.terms().amount();
        var terms = new DiscountTerms(DiscountTarget.FOOD, DiscountKind.FIXED, amount, null, chosen.terms().minimumOrder());
        var coupon = issuer.issue(
            CODE_PREFIX, chosen.campaignId(), null, terms, chosen.window(),
            details -> Coupon.issueAsGift(customerId, PersonalCouponIssuer.SYSTEM_ISSUER, details, now), Optional::empty);
        gifts.insert(new CouponGift(
            coupon.id(), customerId, chosen.reason(), chosen.campaignId(), amount, chosen.window().until(), now, dayOf(now)));
        return new CustomerCoupon(
            PersonalCouponView.of(new CouponView(coupon, null, 0, 0), now), new GiftOrigin(chosen.reason(), chosen.campaignTitle()));
    }

    private static LocalDate dayOf(Instant now) {
        return now.atZone(BookingLocationQueryService.operatingZone()).toLocalDate();
    }
}
