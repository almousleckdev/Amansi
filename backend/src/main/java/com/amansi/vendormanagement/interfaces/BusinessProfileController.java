package com.amansi.vendormanagement.interfaces;

import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.vendormanagement.application.BusinessAdminService;
import com.amansi.vendormanagement.application.BusinessProfileService;
import jakarta.validation.Valid;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/v1/vendor/business")
public class BusinessProfileController {

    private final BusinessAdminService businessAdminService;
    private final BusinessProfileService profileService;

    public BusinessProfileController(BusinessAdminService businessAdminService, BusinessProfileService profileService) {
        this.businessAdminService = businessAdminService;
        this.profileService = profileService;
    }

    @GetMapping
    public BusinessProfileResponse get() {
        return BusinessProfileResponse.from(businessAdminService.getCurrentBusiness());
    }

    @PutMapping
    public BusinessProfileResponse update(@Valid @RequestBody UpdateBusinessProfileRequest request) {
        var business = profileService.updateProfile(
            request.displayName(), request.description(), PhoneNumber.of(request.businessPhoneNumber()),
            Email.of(request.businessEmail()));
        return BusinessProfileResponse.from(business);
    }

    @PostMapping(value = "/logo", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public BusinessProfileResponse replaceLogo(@RequestParam("logo") MultipartFile logo) {
        return BusinessProfileResponse.from(profileService.replaceLogo(logo));
    }

    @PostMapping(value = "/cover-image", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public BusinessProfileResponse replaceCoverImage(@RequestParam("coverImage") MultipartFile coverImage) {
        return BusinessProfileResponse.from(profileService.replaceCoverImage(coverImage));
    }

    @DeleteMapping("/cover-image")
    public BusinessProfileResponse removeCoverImage() {
        return BusinessProfileResponse.from(profileService.removeCoverImage());
    }
}
