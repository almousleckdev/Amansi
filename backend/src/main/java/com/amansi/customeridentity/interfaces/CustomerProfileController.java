package com.amansi.customeridentity.interfaces;

import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/v1/customer/account")
public class CustomerProfileController {

    private final CustomerProfileService profileService;

    public CustomerProfileController(CustomerProfileService profileService) {
        this.profileService = profileService;
    }

    @GetMapping("/profile")
    public CustomerProfileResponse getProfile() {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return CustomerProfileResponse.from(profileService.getProfile(accountId));
    }

    @PutMapping("/profile")
    public CustomerProfileResponse updateProfile(@Valid @RequestBody UpdateCustomerProfileRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return CustomerProfileResponse.from(profileService.updateProfile(accountId, request.name(), request.email()));
    }

    @PostMapping(value = "/avatar", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public CustomerProfileResponse replaceAvatar(@RequestParam("avatar") MultipartFile avatar) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return CustomerProfileResponse.from(profileService.replaceAvatar(accountId, avatar));
    }

    @PostMapping("/delete")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteAccount(@RequestBody CustomerAccountDeletionRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        profileService.deleteAccount(accountId, request.password());
    }
}
