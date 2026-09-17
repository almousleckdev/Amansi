package com.amansi.identityinfrastructure.application;

public interface GoogleIdTokenVerifier {
    String verify(String idToken);
}
