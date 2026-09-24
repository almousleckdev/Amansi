package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class VendorStaffAccountTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");

    @Test
    void creatingAStaffAccountWithAllLocationsScope() {
        var account = VendorStaffAccount.create(
            TenantId.generate(), PhoneNumber.of("+22370000030"), VendorStaffRole.MANAGER, new AllLocations(), NOW);

        assertThat(account.role()).isEqualTo(VendorStaffRole.MANAGER);
        assertThat(account.locationScope()).isInstanceOf(AllLocations.class);
    }

    @Test
    void creatingAStaffAccountWithSpecificLocationsScope() {
        var locationId = UUID.randomUUID();
        var account = VendorStaffAccount.create(
            TenantId.generate(), PhoneNumber.of("+22370000031"), VendorStaffRole.STAFF,
            new SpecificLocations(Set.of(locationId)), NOW);

        assertThat(account.locationScope()).isEqualTo(new SpecificLocations(Set.of(locationId)));
    }

    @Test
    void changingRoleOnANonOwnerSucceeds() {
        var account = VendorStaffAccount.create(
            TenantId.generate(), PhoneNumber.of("+22370000032"), VendorStaffRole.STAFF, new AllLocations(), NOW);

        account.changeRole(VendorStaffRole.MANAGER);

        assertThat(account.role()).isEqualTo(VendorStaffRole.MANAGER);
    }

    @Test
    void changingRoleOnAnOwnerThrows() {
        var account = VendorStaffAccount.create(
            TenantId.generate(), PhoneNumber.of("+22370000033"), VendorStaffRole.OWNER, new AllLocations(), NOW);

        assertThatThrownBy(() -> account.changeRole(VendorStaffRole.MANAGER))
            .isInstanceOf(IllegalStateException.class);
    }

    @Test
    void changingLocationScopeUpdatesIt() {
        var account = VendorStaffAccount.create(
            TenantId.generate(), PhoneNumber.of("+22370000034"), VendorStaffRole.STAFF, new AllLocations(), NOW);
        var newScope = new SpecificLocations(Set.of(UUID.randomUUID()));

        account.changeLocationScope(newScope);

        assertThat(account.locationScope()).isEqualTo(newScope);
    }

    @Test
    void specificLocationsRejectsAnEmptySet() {
        assertThatThrownBy(() -> new SpecificLocations(Set.of())).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void registeringViaPhoneStartsAsAnUnlinkedOwner() {
        var account = VendorStaffAccount.registerViaPhone(PhoneNumber.of("+22370000035"), NOW);

        assertThat(account.role()).isEqualTo(VendorStaffRole.OWNER);
        assertThat(account.businessId()).isNull();
        assertThat(account.isLinkedToBusiness()).isFalse();
        assertThat(account.hasPassword()).isFalse();
    }

    @Test
    void linkingToABusinessSucceedsOnce() {
        var account = VendorStaffAccount.registerViaPhone(PhoneNumber.of("+22370000036"), NOW);
        var businessId = TenantId.generate();

        account.linkToBusiness(businessId);

        assertThat(account.businessId()).isEqualTo(businessId);
        assertThat(account.isLinkedToBusiness()).isTrue();
    }

    @Test
    void linkingToABusinessTwiceThrows() {
        var account = VendorStaffAccount.registerViaPhone(PhoneNumber.of("+22370000037"), NOW);
        account.linkToBusiness(TenantId.generate());

        assertThatThrownBy(() -> account.linkToBusiness(TenantId.generate()))
            .isInstanceOf(IllegalStateException.class);
    }

    @Test
    void recordingOwnerIdentityOnAnOwnerSucceeds() {
        var account = VendorStaffAccount.registerViaPhone(PhoneNumber.of("+22370000038"), NOW);
        var identity = new OwnerIdentity(
            "Ibrahim Traore", IdDocumentType.PASSPORT, "in-memory://id_front/1", "in-memory://id_back/1");

        account.recordOwnerIdentity(identity);

        assertThat(account.ownerIdentity()).isEqualTo(identity);
    }

    @Test
    void recordingOwnerIdentityOnANonOwnerThrows() {
        var account = VendorStaffAccount.create(
            TenantId.generate(), PhoneNumber.of("+22370000039"), VendorStaffRole.STAFF, new AllLocations(), NOW);
        var identity = new OwnerIdentity(
            "Ibrahim Traore", IdDocumentType.PASSPORT, "in-memory://id_front/1", "in-memory://id_back/1");

        assertThatThrownBy(() -> account.recordOwnerIdentity(identity)).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void settingAPasswordHashMarksTheAccountAsHavingAPassword() {
        var account = VendorStaffAccount.registerViaPhone(PhoneNumber.of("+22370000040"), NOW);

        account.setPasswordHash("hashed-value");

        assertThat(account.hasPassword()).isTrue();
        assertThat(account.passwordHash()).isEqualTo("hashed-value");
    }

    @Test
    void deactivatingAndReactivatingAStaffAccountTogglesItsActiveFlag() {
        var account = VendorStaffAccount.create(
            TenantId.generate(), PhoneNumber.of("+22370000031"), VendorStaffRole.STAFF, new AllLocations(), NOW);
        assertThat(account.isActive()).isTrue();

        account.deactivate();
        assertThat(account.isActive()).isFalse();

        account.reactivate();
        assertThat(account.isActive()).isTrue();
    }

    @Test
    void theOwnerAccountCannotBeDeactivated() {
        var owner = VendorStaffAccount.registerViaPhone(PhoneNumber.of("+22370000032"), NOW);

        assertThatThrownBy(owner::deactivate).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void aTemporaryPasswordForcesAChangeUntilTheStaffMemberSetsTheirOwn() {
        var account = VendorStaffAccount.create(
            TenantId.generate(), PhoneNumber.of("+22370000033"), VendorStaffRole.STAFF, new AllLocations(), NOW);

        account.assignTemporaryPassword("hash-1");
        assertThat(account.mustChangePassword()).isTrue();

        account.setPasswordHash("hash-2");
        assertThat(account.mustChangePassword()).isFalse();
        assertThat(account.passwordHash()).isEqualTo("hash-2");
    }

    @Test
    void removingAStaffAccountDeactivatesItAndPreventsReactivation() {
        var account = VendorStaffAccount.create(
            TenantId.generate(), PhoneNumber.of("+22370000034"), VendorStaffRole.STAFF, new AllLocations(), NOW);

        account.remove();

        assertThat(account.isRemoved()).isTrue();
        assertThat(account.isActive()).isFalse();
        assertThatThrownBy(account::reactivate).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void theOwnerAccountCannotBeRemoved() {
        var owner = VendorStaffAccount.registerViaPhone(PhoneNumber.of("+22370000035"), NOW);

        assertThatThrownBy(owner::remove).isInstanceOf(IllegalStateException.class);
    }
}
