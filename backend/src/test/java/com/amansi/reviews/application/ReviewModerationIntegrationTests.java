package com.amansi.reviews.application;

import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.reviews.domain.AdminReviewFilter;
import com.amansi.reviews.domain.ReportReason;
import com.amansi.reviews.domain.ReportStatus;
import com.amansi.reviews.domain.ReviewFilter;
import com.amansi.reviews.domain.ReviewVisibility;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.sharedkernel.TenantId;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class ReviewModerationIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    ReviewModerationService moderation;

    @Autowired
    ReviewReportService customerReports;

    @Autowired
    ReviewQueryService publicReviews;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    UUID kind;
    UUID rude;
    UUID author;

    @BeforeEach
    void seedReviews() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        author = UUID.randomUUID();
        kind = seed.review(business, location, author, "Awa T.", 5, "Délicieux");
        rude = seed.review(business, location, UUID.randomUUID(), "Moussa K.", 1, "Insulte au restaurant");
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

    private int publicCount() {
        return publicReviews.reviewsOf(location, ReviewFilter.ALL, PageRequest.of(0, 50, 50)).reviews().items().size();
    }

    @Test
    void aHiddenReviewDisappearsFromThePublicListAndTheAverage() {
        assertThat(publicCount()).isEqualTo(2);

        moderation.hide(rude, "  Abusive language  ");

        assertThat(publicCount()).isEqualTo(1);
        var summary = publicReviews.summaryOf(location);
        assertThat(summary.count()).isEqualTo(1);
        assertThat(summary.average()).isEqualTo(5.0);
        var hidden = moderation.search(new AdminReviewFilter(ReviewVisibility.HIDDEN, null, null, false, null, null, false), PageRequest.of(0, 20, 100));
        assertThat(hidden.items()).singleElement().satisfies(view -> {
            assertThat(view.hiddenReason()).isEqualTo("Abusive language");
            assertThat(view.businessName()).isEqualTo("Chez Awa");
            assertThat(view.locationName()).isEqualTo("Awa Hamdallaye");
        });
    }

    @Test
    void restoringAReviewPutsItBackOnThePublicPage() {
        moderation.hide(rude, "Abusive language");

        moderation.restore(rude);

        assertThat(publicCount()).isEqualTo(2);
        assertThatThrownBy(() -> moderation.restore(rude)).isInstanceOf(ConflictException.class);
    }

    @Test
    void hidingNeedsAReasonAndThePermission() {
        assertThatThrownBy(() -> moderation.hide(rude, "   ")).isInstanceOf(IllegalArgumentException.class);
        asAdmin(Permission.REVIEW_READ);
        assertThatThrownBy(() -> moderation.hide(rude, "Abusive language")).isInstanceOf(AuthorizationDeniedException.class);
        assertThat(publicCount()).isEqualTo(2);
    }

    @Test
    void anUnknownReviewIsNotFound() {
        assertThatThrownBy(() -> moderation.hide(UUID.randomUUID(), "x")).isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void aCustomerCanReportSomeoneElsesReviewOnlyOnce() {
        var reporter = UUID.randomUUID();

        customerReports.reportAsCustomer(reporter, rude, ReportReason.OFFENSIVE, "Insults staff");

        assertThatThrownBy(() -> customerReports.reportAsCustomer(reporter, rude, ReportReason.SPAM, null))
            .isInstanceOf(ConflictException.class);
        var open = moderation.reports(ReportStatus.OPEN, PageRequest.of(0, 20, 100));
        assertThat(open.items()).singleElement().satisfies(view -> {
            assertThat(view.report().reason()).isEqualTo(ReportReason.OFFENSIVE);
            assertThat(view.report().details()).isEqualTo("Insults staff");
            assertThat(view.businessName()).isEqualTo("Chez Awa");
            assertThat(view.comment()).isEqualTo("Insulte au restaurant");
        });
    }

    @Test
    void aCustomerCannotReportTheirOwnReviewOrAHiddenOne() {
        assertThatThrownBy(() -> customerReports.reportAsCustomer(author, kind, ReportReason.OTHER, null))
            .isInstanceOf(ConflictException.class);
        moderation.hide(rude, "Abusive language");
        assertThatThrownBy(() -> customerReports.reportAsCustomer(UUID.randomUUID(), rude, ReportReason.OTHER, null))
            .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void acceptingAReportHidesTheReviewAndClosesEveryOpenReportOnIt() {
        customerReports.reportAsCustomer(UUID.randomUUID(), rude, ReportReason.OFFENSIVE, null);
        customerReports.reportAsCustomer(UUID.randomUUID(), rude, ReportReason.SPAM, null);
        var first = moderation.reports(ReportStatus.OPEN, PageRequest.of(0, 20, 100)).items().getFirst().report().id();

        moderation.resolve(first, ReportResolution.HIDE_REVIEW, null);

        assertThat(publicCount()).isEqualTo(1);
        assertThat(moderation.reports(ReportStatus.OPEN, PageRequest.of(0, 20, 100)).items()).isEmpty();
        assertThat(moderation.reports(ReportStatus.RESOLVED, PageRequest.of(0, 20, 100)).total()).isEqualTo(2);
        assertThat(moderation.search(new AdminReviewFilter(ReviewVisibility.HIDDEN, null, null, false, null, null, false), PageRequest.of(0, 20, 100))
            .items().getFirst().hiddenReason()).isEqualTo("Removed after a report");
    }

    @Test
    void dismissingAReportLeavesTheReviewVisible() {
        customerReports.reportAsCustomer(UUID.randomUUID(), kind, ReportReason.FAKE, null);
        var report = moderation.reports(ReportStatus.OPEN, PageRequest.of(0, 20, 100)).items().getFirst().report().id();

        moderation.resolve(report, ReportResolution.DISMISS, "Genuine customer");

        assertThat(publicCount()).isEqualTo(2);
        var dismissed = moderation.reports(ReportStatus.DISMISSED, PageRequest.of(0, 20, 100)).items();
        assertThat(dismissed).singleElement().satisfies(view -> assertThat(view.report().resolutionNote()).isEqualTo("Genuine customer"));
        assertThatThrownBy(() -> moderation.resolve(report, ReportResolution.DISMISS, null)).isInstanceOf(ConflictException.class);
    }

    @Test
    void theAdminListFiltersByRatingSearchAndReported() {
        customerReports.reportAsCustomer(UUID.randomUUID(), rude, ReportReason.OFFENSIVE, null);

        var lowRated = moderation.search(new AdminReviewFilter(null, 1, null, false, null, null, false), PageRequest.of(0, 20, 100));
        var searched = moderation.search(new AdminReviewFilter(null, null, "délicieux", false, null, null, false), PageRequest.of(0, 20, 100));
        var reported = moderation.search(new AdminReviewFilter(null, null, null, true, null, null, false), PageRequest.of(0, 20, 100));
        var byRestaurant = moderation.search(new AdminReviewFilter(null, null, "chez awa", false, null, null, false), PageRequest.of(0, 20, 100));

        assertThat(lowRated.items()).extracting(view -> view.id()).containsExactly(rude);
        assertThat(searched.items()).extracting(view -> view.id()).containsExactly(kind);
        assertThat(reported.items()).singleElement().satisfies(view -> {
            assertThat(view.id()).isEqualTo(rude);
            assertThat(view.openReports()).isEqualTo(1);
        });
        assertThat(byRestaurant.total()).isEqualTo(2);
    }

    @Test
    void readingModerationDataNeedsTheReadPermission() {
        asAdmin(Permission.CATEGORY_READ);

        assertThatThrownBy(() -> moderation.search(new AdminReviewFilter(null, null, null, false, null, null, false), PageRequest.of(0, 20, 100)))
            .isInstanceOf(AuthorizationDeniedException.class);
        assertThat(TenantId.of(business)).isNotNull();
    }
}
