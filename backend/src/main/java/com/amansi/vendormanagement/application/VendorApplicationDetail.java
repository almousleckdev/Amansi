package com.amansi.vendormanagement.application;

import java.util.List;

public record VendorApplicationDetail(
    VendorApplicationSummary summary, String businessPhoneNumber, String businessEmail,
    String certificateDocumentUrl, String logoUrl, VendorApplicationOwner owner, List<String> categories,
    List<VendorApplicationLocation> locations) {
}
