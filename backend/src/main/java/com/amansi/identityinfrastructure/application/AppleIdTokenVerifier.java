package com.amansi.identityinfrastructure.application;

public interface AppleIdTokenVerifier {
    String verify(String idToken);
}
