package com.amansi.notifications.application;

import com.amansi.notifications.domain.EmailMessage;
import com.amansi.platform.api.ProviderUnavailableException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.RateLimiter;
import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class ContactMessageServiceTests {

    private final List<EmailMessage> sent = new ArrayList<>();
    private final Map<String, Integer> counts = new HashMap<>();
    private final RateLimiter rateLimiter = (key, max, window) -> counts.merge(key, 1, Integer::sum) <= max;
    private final ContactMessageService service = new ContactMessageService(sent::add, rateLimiter, "contact@naddinaexpress.com");

    private ContactMessage from(String email) {
        return new ContactMessage("Awa", email, null, "Hello", "Bonjour");
    }

    @Test
    void aMessageIsMailedToTheConfiguredRecipient() {
        service.submit(from("awa@example.com"));

        assertThat(sent).singleElement().satisfies(email -> assertThat(email.to()).isEqualTo("contact@naddinaexpress.com"));
    }

    @Test
    void aSenderIsStoppedAfterThreeMessagesInAnHourWhateverTheCase() {
        service.submit(from("awa@example.com"));
        service.submit(from("AWA@example.com"));
        service.submit(from("awa@example.com"));

        assertThatThrownBy(() -> service.submit(from("Awa@Example.com"))).isInstanceOf(RateLimitedException.class);
        assertThat(sent).hasSize(3);
    }

    @Test
    void anotherSenderIsNotAffected() {
        for (int i = 0; i < 3; i++) {
            service.submit(from("awa@example.com"));
        }

        service.submit(from("moussa@example.com"));

        assertThat(sent).hasSize(4);
    }

    @Test
    void theWholeSiteIsStoppedAfterOneHundredMessagesInAnHour() {
        for (int i = 0; i < ContactMessageService.MAX_OVERALL_PER_HOUR; i++) {
            service.submit(from("sender" + i + "@example.com"));
        }

        assertThatThrownBy(() -> service.submit(from("late@example.com"))).isInstanceOf(RateLimitedException.class);
    }

    @Test
    void aMailServerFailureReachesTheCaller() {
        var failing = new ContactMessageService(message -> {
            throw new ProviderUnavailableException("the email could not be sent", new RuntimeException());
        }, rateLimiter, "contact@naddinaexpress.com");

        assertThatThrownBy(() -> failing.submit(from("awa@example.com"))).isInstanceOf(ProviderUnavailableException.class);
    }
}
