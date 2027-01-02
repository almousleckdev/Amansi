package com.amansi.reviews.application;

import com.amansi.cartordering.application.ReviewableOrder;
import com.amansi.cartordering.application.ReviewableOrderQuery;
import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.deliverydispatch.application.DeliveryDriverQuery;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.reviews.domain.Rating;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewRepository;
import com.amansi.testsupport.MutableClock;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.dao.DuplicateKeyException;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class ReviewServiceTests {

    private static final Instant NOW = Instant.parse("2026-10-05T12:00:00Z");

    private final UUID customerId = UUID.randomUUID();
    private final UUID orderId = UUID.randomUUID();
    private final UUID driverId = UUID.randomUUID();
    private final ReviewableOrderQuery orders = mock(ReviewableOrderQuery.class);
    private final DeliveryDriverQuery deliveries = mock(DeliveryDriverQuery.class);
    private final CustomerProfileService customers = mock(CustomerProfileService.class);
    private final ReviewRepository repository = mock(ReviewRepository.class);
    private final ReviewService service =
        new ReviewService(
            orders, deliveries, repository, new ReviewDesk(customers, repository, event -> { }), new MutableClock(NOW));

    @BeforeEach
    void aDeliveredOrderWithADriverAndANamedCustomer() {
        var account = mock(CustomerAccount.class);
        when(account.name()).thenReturn("Awa Traoré");
        when(customers.getProfile(customerId)).thenReturn(account);
        when(orders.deliveredOrderOf(customerId, orderId))
            .thenReturn(Optional.of(new ReviewableOrder(orderId, UUID.randomUUID(), UUID.randomUUID())));
        when(deliveries.driverOfDeliveredOrder(orderId)).thenReturn(Optional.of(driverId));
        when(repository.findByOrderAndCustomer(orderId, customerId)).thenReturn(Optional.empty());
    }

    @Test
    void writesTheRestaurantAndTheDriverRatingsUnderTheCustomerName() {
        var review = service.write(customerId, orderId, 5, " Délicieux ", 4, "Rapide", null);

        assertThat(review.reviewerName()).isEqualTo("Awa Traoré");
        assertThat(review.rating()).isEqualTo(new Rating(5));
        assertThat(review.comment()).isEqualTo("Délicieux");
        assertThat(review.driverFeedback().driverId()).isEqualTo(driverId);
        assertThat(review.driverFeedback().rating()).isEqualTo(new Rating(4));
        assertThat(review.createdAt()).isEqualTo(NOW);
        verify(repository).save(review);
    }

    @Test
    void theDriverRatingIsOptional() {
        var review = service.write(customerId, orderId, 3, null, null, null, null);

        assertThat(review.driverFeedback()).isNull();
    }

    @Test
    void anOrderThatIsNotDeliveredCannotBeReviewed() {
        when(orders.deliveredOrderOf(customerId, orderId)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.write(customerId, orderId, 5, null, null, null, null))
            .isInstanceOfSatisfying(ConflictException.class, e -> assertThat(e.code()).isEqualTo("ORDER_NOT_REVIEWABLE"));
        verify(repository, never()).save(any());
    }

    @Test
    void anOrderCanBeReviewedOnlyOnce() {
        when(repository.findByOrderAndCustomer(orderId, customerId)).thenReturn(Optional.of(mock(Review.class)));

        assertThatThrownBy(() -> service.write(customerId, orderId, 5, null, null, null, null))
            .isInstanceOfSatisfying(ConflictException.class, e -> assertThat(e.code()).isEqualTo("ALREADY_REVIEWED"));
    }

    @Test
    void aReviewWrittenAtTheSameTimeByAnotherRequestIsReportedAsAlreadyReviewed() {
        doThrow(new DuplicateKeyException("duplicate")).when(repository).save(any());

        assertThatThrownBy(() -> service.write(customerId, orderId, 5, null, null, null, null))
            .isInstanceOfSatisfying(ConflictException.class, e -> assertThat(e.code()).isEqualTo("ALREADY_REVIEWED"));
    }

    @Test
    void ratingADriverNeedsADeliveryWithADriver() {
        when(deliveries.driverOfDeliveredOrder(orderId)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.write(customerId, orderId, 5, null, 4, null, null))
            .isInstanceOf(ConflictException.class);
    }

    @Test
    void aRatingOutsideOneToFiveIsRefused() {
        assertThatThrownBy(() -> service.write(customerId, orderId, 6, null, null, null, null))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void readingAReviewThatDoesNotExistIsNotFound() {
        assertThatThrownBy(() -> service.reviewOf(customerId, orderId)).isInstanceOf(ResourceNotFoundException.class);
    }

    private String photo(String name) {
        return "https://res.cloudinary.com/amansi/image/upload/v1/amansi/driver/" + customerId + "/" + name + ".jpg";
    }

    @Test
    void keepsTheCustomersOwnPhotosOnTheReview() {
        var review = service.write(customerId, orderId, 5, "Super", null, null, List.of(photo("a"), photo("b")));

        assertThat(review.imageUrls()).containsExactly(photo("a"), photo("b"));
        verify(repository).save(review);
    }

    @Test
    void refusesAPhotoThatDoesNotBelongToTheCustomer() {
        var someoneElses = "https://res.cloudinary.com/amansi/image/upload/v1/amansi/driver/" + UUID.randomUUID() + "/x.jpg";

        assertThatThrownBy(() -> service.write(customerId, orderId, 5, null, null, null, List.of(someoneElses)))
            .isInstanceOf(IllegalArgumentException.class);
        verify(repository, never()).save(any());
    }

    @Test
    void refusesMoreThanFourPhotos() {
        var five = List.of(photo("1"), photo("2"), photo("3"), photo("4"), photo("5"));

        assertThatThrownBy(() -> service.write(customerId, orderId, 5, null, null, null, five))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
