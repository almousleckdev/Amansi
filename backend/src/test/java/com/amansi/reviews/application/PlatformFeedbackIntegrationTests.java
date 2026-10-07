package com.amansi.reviews.application;

import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.reviews.domain.FeedbackAuthorType;
import com.amansi.reviews.domain.FeedbackKind;
import com.amansi.reviews.domain.FeedbackStatus;
import com.amansi.reviews.domain.FeedbackTopic;
import com.amansi.reviews.domain.PlatformFeedbackFilter;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class PlatformFeedbackIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    PlatformFeedbackService feedback;

    UUID business;

    @BeforeEach
    void seedBusiness() {
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        asAdmin(Permission.REVIEW_READ, Permission.REVIEW_MODERATE);
    }

    @AfterEach
    void clear() {
        AdminActorContext.clear();
        TenantContext.clear();
    }

    private void asAdmin(Permission... permissions) {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(permissions)));
    }

    private PlatformFeedbackFilter all() {
        return new PlatformFeedbackFilter(List.of(FeedbackKind.values()), null, null, null, null, null, null, null);
    }

    private void vendorSubmits(FeedbackKind kind, Integer rating, String message) {
        TenantContext.set(TenantId.of(business));
        feedback.submitAsVendor(UUID.randomUUID(), kind, FeedbackTopic.APP, rating, message);
        TenantContext.clear();
    }

    @Test
    void everyKindOfUserCanLeaveFeedbackAndAdminsSeeWhoItCameFrom() {
        feedback.submitAsCustomer(UUID.randomUUID(), FeedbackKind.REVIEW, FeedbackTopic.APP, 4, "Easy to use");
        feedback.submitAsDriver(UUID.randomUUID(), FeedbackKind.ISSUE, FeedbackTopic.DELIVERY, null, "Map freezes");
        vendorSubmits(FeedbackKind.IMPROVEMENT, null, "Let us print tickets");

        var page = feedback.search(all(), PageRequest.of(0, 20, 100));

        assertThat(page.total()).isEqualTo(3);
        assertThat(page.items()).extracting(view -> view.authorType())
            .containsExactlyInAnyOrder(FeedbackAuthorType.CUSTOMER, FeedbackAuthorType.DRIVER, FeedbackAuthorType.VENDOR);
        assertThat(page.items()).anyMatch(view -> view.authorLabel().equals("Chez Awa"));
    }

    @Test
    void adminsFilterByKindAuthorTopicAndText() {
        feedback.submitAsCustomer(UUID.randomUUID(), FeedbackKind.REVIEW, FeedbackTopic.APP, 5, null);
        feedback.submitAsDriver(UUID.randomUUID(), FeedbackKind.ISSUE, FeedbackTopic.DELIVERY, null, "Map freezes");
        vendorSubmits(FeedbackKind.ISSUE, null, "Orders arrive twice");
        var paging = PageRequest.of(0, 20, 100);

        var issues = feedback.search(new PlatformFeedbackFilter(List.of(FeedbackKind.ISSUE), null, null, null, null, null, null, null), paging);
        var drivers = feedback.search(new PlatformFeedbackFilter(List.of(FeedbackKind.ISSUE), FeedbackAuthorType.DRIVER, null, null, null, null, null, null), paging);
        var delivery = feedback.search(new PlatformFeedbackFilter(List.of(FeedbackKind.ISSUE), null, null, FeedbackTopic.DELIVERY, null, null, null, null), paging);
        var text = feedback.search(new PlatformFeedbackFilter(List.of(FeedbackKind.ISSUE), null, null, null, null, "twice", null, null), paging);
        var reviews = feedback.search(new PlatformFeedbackFilter(List.of(FeedbackKind.REVIEW), null, null, null, 5, null, null, null), paging);

        assertThat(issues.total()).isEqualTo(2);
        assertThat(drivers.total()).isEqualTo(1);
        assertThat(delivery.total()).isEqualTo(1);
        assertThat(text.items()).singleElement().satisfies(view -> assertThat(view.authorLabel()).isEqualTo("Chez Awa"));
        assertThat(reviews.total()).isEqualTo(1);
    }

    @Test
    void aReviewNeedsARatingAndAnIssueNeedsAMessage() {
        assertThatThrownBy(() -> feedback.submitAsCustomer(UUID.randomUUID(), FeedbackKind.REVIEW, FeedbackTopic.APP, null, "ok"))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> feedback.submitAsCustomer(UUID.randomUUID(), FeedbackKind.ISSUE, FeedbackTopic.APP, null, "  "))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> feedback.submitAsCustomer(UUID.randomUUID(), FeedbackKind.ISSUE, FeedbackTopic.APP, 3, "Broken"))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void anIssueIsClosedOnceWithAnOutcome() {
        feedback.submitAsDriver(UUID.randomUUID(), FeedbackKind.ISSUE, FeedbackTopic.APP, null, "Crash on start");
        var id = feedback.search(all(), PageRequest.of(0, 20, 100)).items().get(0).id();

        feedback.close(id, FeedbackStatus.RESOLVED, "Fixed in 1.2");

        var closed = feedback.search(all(), PageRequest.of(0, 20, 100)).items().get(0);
        assertThat(closed.status()).isEqualTo(FeedbackStatus.RESOLVED);
        assertThat(closed.resolutionNote()).isEqualTo("Fixed in 1.2");
        assertThatThrownBy(() -> feedback.close(id, FeedbackStatus.DISMISSED, null)).isInstanceOf(ConflictException.class);
    }

    @Test
    void aReviewOfThePlatformCannotBeClosed() {
        feedback.submitAsCustomer(UUID.randomUUID(), FeedbackKind.REVIEW, FeedbackTopic.APP, 5, "Great");
        var id = feedback.search(all(), PageRequest.of(0, 20, 100)).items().get(0).id();

        assertThatThrownBy(() -> feedback.close(id, FeedbackStatus.RESOLVED, null)).isInstanceOf(ConflictException.class);
    }

    @Test
    void closingNeedsTheModeratePermissionAndReadingNeedsTheReadPermission() {
        feedback.submitAsDriver(UUID.randomUUID(), FeedbackKind.ISSUE, FeedbackTopic.APP, null, "Crash on start");
        var id = feedback.search(all(), PageRequest.of(0, 20, 100)).items().get(0).id();

        asAdmin(Permission.REVIEW_READ);
        assertThatThrownBy(() -> feedback.close(id, FeedbackStatus.RESOLVED, null)).isInstanceOf(AuthorizationDeniedException.class);
        asAdmin();
        assertThatThrownBy(() -> feedback.search(all(), PageRequest.of(0, 20, 100))).isInstanceOf(AuthorizationDeniedException.class);
    }
}
