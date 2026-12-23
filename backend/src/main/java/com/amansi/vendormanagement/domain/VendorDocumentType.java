package com.amansi.vendormanagement.domain;

public enum VendorDocumentType {
    BUSINESS_CERTIFICATE,
    BUSINESS_LOGO,
    BUSINESS_COVER_IMAGE,
    OWNER_ID_FRONT,
    OWNER_ID_BACK;

    public boolean sensitive() {
        return this != BUSINESS_LOGO && this != BUSINESS_COVER_IMAGE;
    }
}
