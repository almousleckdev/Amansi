package com.amansi.vendormanagement.domain;

public record OwnerIdentity(String fullName, IdDocumentType idDocumentType, String idFrontUrl, String idBackUrl) {

    public OwnerIdentity {
        if (fullName == null || fullName.isBlank()) {
            throw new IllegalArgumentException("owner full name must not be blank");
        }
        if (idDocumentType == null) {
            throw new IllegalArgumentException("owner id document type must not be null");
        }
        if (idFrontUrl == null || idFrontUrl.isBlank()) {
            throw new IllegalArgumentException("owner id front document is required");
        }
        if (idBackUrl == null || idBackUrl.isBlank()) {
            throw new IllegalArgumentException("owner id back document is required");
        }
    }
}
