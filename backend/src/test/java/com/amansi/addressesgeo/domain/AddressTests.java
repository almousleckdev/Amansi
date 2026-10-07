package com.amansi.addressesgeo.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class AddressTests {

    private static final Instant NOW = Instant.parse("2026-09-25T12:00:00Z");
    private static final GeoPoint PIN = GeoPoint.of(12.6392, -8.0029);
    private static final UUID CUSTOMER = UUID.randomUUID();
    private static final String RECIPIENT_NAME = "Awa Traore";
    private static final String RECIPIENT_PHONE = "+22370000000";

    private static Address address(String label, String landmark, String note) {
        return Address.create(
            CUSTOMER, label, PIN, landmark, note, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null, null, false, NOW);
    }

    @Test
    void createTrimsTextAndRecordsOwnerPinAndTimestamps() {
        var created = Address.create(
            CUSTOMER, "  Home  ", PIN, "  blue gate near Total station  ", "  call on arrival  ",
            "  " + RECIPIENT_NAME + "  ", RECIPIENT_PHONE, null, "  rue 123  ", "  ACI 2000  ", "  Bamako  ",
            "  floor 2, door B  ", true, NOW);

        assertThat(created.customerId()).isEqualTo(CUSTOMER);
        assertThat(created.label()).isEqualTo("Home");
        assertThat(created.landmark()).isEqualTo("blue gate near Total station");
        assertThat(created.deliveryNote()).isEqualTo("call on arrival");
        assertThat(created.recipientName()).isEqualTo(RECIPIENT_NAME);
        assertThat(created.recipientPhone()).isEqualTo(RECIPIENT_PHONE);
        assertThat(created.street()).isEqualTo("rue 123");
        assertThat(created.neighborhood()).isEqualTo("ACI 2000");
        assertThat(created.city()).isEqualTo("Bamako");
        assertThat(created.buildingDetails()).isEqualTo("floor 2, door B");
        assertThat(created.pin()).isEqualTo(PIN);
        assertThat(created.isDefault()).isTrue();
        assertThat(created.createdAt()).isEqualTo(NOW);
        assertThat(created.updatedAt()).isEqualTo(NOW);
        assertThat(created.id()).isNotNull();
    }

    @Test
    void blankDeliveryNoteIsStoredAsAbsent() {
        assertThat(address("Home", "blue gate", "   ").deliveryNote()).isNull();
        assertThat(address("Home", "blue gate", null).deliveryNote()).isNull();
        assertThat(address("Home", "blue gate", "").deliveryNote()).isNull();
    }

    @Test
    void labelMustBeBetweenOneAndFiftyCharactersAfterTrimming() {
        assertThat(address("H", "blue gate", null).label()).isEqualTo("H");
        assertThat(address("x".repeat(50), "blue gate", null).label()).hasSize(50);
        assertThat(address("  " + "x".repeat(50) + "  ", "blue gate", null).label()).hasSize(50);
        assertThatThrownBy(() -> address("x".repeat(51), "blue gate", null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> address("", "blue gate", null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> address("   ", "blue gate", null)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void landmarkMustBeBetweenThreeAndTwoHundredCharactersAfterTrimming() {
        assertThat(address("Home", "abc", null).landmark()).isEqualTo("abc");
        assertThat(address("Home", "x".repeat(200), null).landmark()).hasSize(200);
        assertThatThrownBy(() -> address("Home", "ab", null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> address("Home", "  ab  ", null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> address("Home", "   ", null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> address("Home", "x".repeat(201), null)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void deliveryNoteMayBeAtMostTwoHundredCharacters() {
        assertThat(address("Home", "blue gate", "x".repeat(200)).deliveryNote()).hasSize(200);
        assertThatThrownBy(() -> address("Home", "blue gate", "x".repeat(201))).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void recipientNameIsRequiredAndAtMostOneHundredCharacters() {
        assertThatThrownBy(() -> Address.create(
                CUSTOMER, "Home", PIN, "blue gate", null, "", RECIPIENT_PHONE, null, null, null, null, null, false, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> Address.create(
                CUSTOMER, "Home", PIN, "blue gate", null, "x".repeat(101), RECIPIENT_PHONE, null, null, null, null, null,
                false, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThat(Address.create(
                CUSTOMER, "Home", PIN, "blue gate", null, "x".repeat(100), RECIPIENT_PHONE, null, null, null, null, null,
                false, NOW).recipientName())
            .hasSize(100);
    }

    @Test
    void recipientPhoneMustBeAValidPhoneNumber() {
        assertThatThrownBy(() -> Address.create(
                CUSTOMER, "Home", PIN, "blue gate", null, RECIPIENT_NAME, "not-a-phone", null, null, null, null, null,
                false, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThat(address("Home", "blue gate", null).recipientPhone()).isEqualTo(RECIPIENT_PHONE);
    }

    @Test
    void streetNeighborhoodCityAndBuildingDetailsAreOptional() {
        var created = address("Home", "blue gate", null);

        assertThat(created.street()).isNull();
        assertThat(created.neighborhood()).isNull();
        assertThat(created.city()).isNull();
        assertThat(created.buildingDetails()).isNull();
        assertThatThrownBy(() -> Address.create(
                CUSTOMER, "Home", PIN, "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, null, "x".repeat(201), null, null,
                null, false, NOW))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void nonFiniteCoordinatesAreRejected() {
        assertThatThrownBy(() -> Address.create(
                CUSTOMER, "Home", GeoPoint.of(Double.NaN, -8.0), "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, null,
                null, null, null, null, false, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> Address.create(
                CUSTOMER, "Home", GeoPoint.of(12.0, Double.NaN), "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, null,
                null, null, null, null, false, NOW))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void editReplacesTheDetailsKeepsOwnerAndDefaultAndBumpsUpdatedAt() {
        var created = Address.create(
            CUSTOMER, "Home", PIN, "blue gate", "note", RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null, null,
            true, NOW);
        var later = NOW.plus(Duration.ofHours(1));

        created.edit(
            "Work", GeoPoint.of(12.65, -8.01), "green door", null, "Bakary Coulibaly", "+22371111111", null, "rue 45",
            "Hamdallaye", "Bamako", "gate 3", later);

        assertThat(created.label()).isEqualTo("Work");
        assertThat(created.pin()).isEqualTo(GeoPoint.of(12.65, -8.01));
        assertThat(created.landmark()).isEqualTo("green door");
        assertThat(created.deliveryNote()).isNull();
        assertThat(created.recipientName()).isEqualTo("Bakary Coulibaly");
        assertThat(created.recipientPhone()).isEqualTo("+22371111111");
        assertThat(created.street()).isEqualTo("rue 45");
        assertThat(created.neighborhood()).isEqualTo("Hamdallaye");
        assertThat(created.city()).isEqualTo("Bamako");
        assertThat(created.buildingDetails()).isEqualTo("gate 3");
        assertThat(created.customerId()).isEqualTo(CUSTOMER);
        assertThat(created.isDefault()).isTrue();
        assertThat(created.createdAt()).isEqualTo(NOW);
        assertThat(created.updatedAt()).isEqualTo(later);
    }

    @Test
    void editAppliesTheSameFieldRules() {
        var created = address("Home", "blue gate", null);

        assertThatThrownBy(() -> created.edit(
                "", PIN, "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null, null, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> created.edit(
                "Home", PIN, "ab", null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null, null, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> created.edit(
                "Home", GeoPoint.of(Double.POSITIVE_INFINITY, 0), "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, null,
                null, null, null, null, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> created.edit(
                "Home", PIN, "blue gate", null, "", RECIPIENT_PHONE, null, null, null, null, null, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> created.edit(
                "Home", PIN, "blue gate", null, RECIPIENT_NAME, "not-a-phone", null, null, null, null, null, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThat(created.label()).isEqualTo("Home");
    }

    @Test
    void markDefaultSetsTheFlagAndBumpsUpdatedAtAndClearDefaultOnlyClearsTheFlag() {
        var created = address("Home", "blue gate", null);
        var later = NOW.plus(Duration.ofMinutes(5));

        created.markDefault(later);
        assertThat(created.isDefault()).isTrue();
        assertThat(created.updatedAt()).isEqualTo(later);

        created.clearDefault();
        assertThat(created.isDefault()).isFalse();
        assertThat(created.updatedAt()).isEqualTo(later);
    }

    @Test
    void reconstituteRestoresEveryFieldWithoutValidatingAgainstNow() {
        var id = UUID.randomUUID();
        var restored = Address.reconstitute(
            id, CUSTOMER, "Home", PIN, "blue gate", "note", RECIPIENT_NAME, RECIPIENT_PHONE, null, "rue 1", "ACI 2000",
            "Bamako", "gate 1", true, NOW, NOW.plusSeconds(60));

        assertThat(restored.id()).isEqualTo(id);
        assertThat(restored.recipientName()).isEqualTo(RECIPIENT_NAME);
        assertThat(restored.recipientPhone()).isEqualTo(RECIPIENT_PHONE);
        assertThat(restored.street()).isEqualTo("rue 1");
        assertThat(restored.isDefault()).isTrue();
        assertThat(restored.createdAt()).isEqualTo(NOW);
        assertThat(restored.updatedAt()).isEqualTo(NOW.plusSeconds(60));
    }

    @Test
    void reconstituteToleratesMissingRecipientDetailsFromBeforeTheyExisted() {
        var restored = Address.reconstitute(
            UUID.randomUUID(), CUSTOMER, "Home", PIN, "blue gate", null, null, null, null, null, null, null, null, false,
            NOW, NOW);

        assertThat(restored.recipientName()).isNull();
        assertThat(restored.recipientPhone()).isNull();
    }

    @Test
    void theRecipientGenderIsOptionalAndKept() {
        var withGender = Address.create(
            CUSTOMER, "Home", PIN, "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, Gender.FEMALE, null, null, null,
            null, false, NOW);

        assertThat(withGender.recipientGender()).isEqualTo(Gender.FEMALE);
        assertThat(address("Home", "blue gate", null).recipientGender()).isNull();
    }

    @Test
    void editingCanChangeOrClearTheRecipientGender() {
        var created = Address.create(
            CUSTOMER, "Home", PIN, "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, Gender.MALE, null, null, null,
            null, false, NOW);

        created.edit("Home", PIN, "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, Gender.FEMALE, null, null, null, null, NOW);
        assertThat(created.recipientGender()).isEqualTo(Gender.FEMALE);

        created.edit("Home", PIN, "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null, null, NOW);
        assertThat(created.recipientGender()).isNull();
    }
}
