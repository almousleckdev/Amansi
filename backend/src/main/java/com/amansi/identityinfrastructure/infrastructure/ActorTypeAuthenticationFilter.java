package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.api.SessionReplacedException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import org.springframework.web.util.UrlPathHelper;
import tools.jackson.databind.ObjectMapper;

import java.io.IOException;
import java.util.LinkedHashMap;

@Component
public class ActorTypeAuthenticationFilter extends OncePerRequestFilter {

    private static final UrlPathHelper PATH_HELPER = UrlPathHelper.defaultInstance;

    private final TokenService tokenService;
    private final ObjectMapper objectMapper;

    public ActorTypeAuthenticationFilter(TokenService tokenService, ObjectMapper objectMapper) {
        this.tokenService = tokenService;
        this.objectMapper = objectMapper;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        try {
            String path = PATH_HELPER.getPathWithinApplication(request);
            var publicRead = isPublicCatalogRead(request.getMethod(), path);
            var requirement = publicRead ? null : resolveRequirement(path);

            if (publicRead) {
                identifyOptionally(request);
            }
            if (requirement == null) {
                filterChain.doFilter(request, response);
                return;
            }

            String authHeader = request.getHeader("Authorization");
            if (authHeader == null || !authHeader.startsWith("Bearer ")) {
                writeUnauthorized(response, new InvalidCredentialsException("missing bearer token"));
                return;
            }

            String token = authHeader.substring("Bearer ".length());
            var authenticated = tokenService.validateAccessToken(token, requirement.actorType(), requirement.purpose());
            AuthenticatedActorContext.set(authenticated);

            filterChain.doFilter(request, response);
        } catch (InvalidCredentialsException e) {
            writeUnauthorized(response, e);
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    private void identifyOptionally(HttpServletRequest request) {
        String authHeader = request.getHeader("Authorization");
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            return;
        }
        try {
            var token = authHeader.substring("Bearer ".length());
            AuthenticatedActorContext.set(tokenService.validateAccessToken(token, ActorType.CUSTOMER, TokenPurpose.ACCESS));
        } catch (InvalidCredentialsException ignored) {
            AuthenticatedActorContext.clear();
        }
    }

    private static boolean isPublicCatalogRead(String method, String path) {
        if (!HttpMethod.GET.matches(method)) {
            return false;
        }
        return path.equals("/api/v1/customer/storefront/locations")
            || path.matches("/api/v1/customer/storefront/locations/[^/]+/(menu|reviews|booking-slots|booking-terms)")
            || path.matches("/api/v1/customer/storefront/tables/[^/]+")
            || path.matches("/api/v1/customer/storefront/(promotions|new-restaurants|campaigns)")
            || path.equals("/api/v1/customer/offers")
            || path.equals("/api/v1/customer/pricing")
            || path.equals("/api/v1/customer/promotions/active");
    }

    private ActorTypeAuthenticationFilterRequirement resolveRequirement(String path) {
        if (path.matches("/api/v1/customer/auth/otp/.*")
                || path.equals("/api/v1/customer/auth/google")
                || path.equals("/api/v1/customer/auth/apple")
                || path.equals("/api/v1/customer/auth/refresh")
                || path.equals("/api/v1/customer/auth/password/login")
                || path.matches("/api/v1/driver/auth/otp/.*")
                || path.equals("/api/v1/driver/auth/refresh")
                || path.equals("/api/v1/driver/auth/password/login")
                || path.matches("/api/v1/vendor/auth/otp/.*")
                || path.equals("/api/v1/vendor/auth/refresh")
                || path.equals("/api/v1/vendor/auth/password/login")
                || path.equals("/api/v1/admin/auth/login")
                || path.equals("/api/v1/admin/auth/refresh")) {
            return null;
        }
        if (path.equals("/api/v1/driver/auth/status")
                || path.equals("/api/v1/driver/auth/account/delete")
                || path.equals("/api/v1/driver/auth/password/set")
                || path.startsWith("/api/v1/driver/profile")) {
            return new ActorTypeAuthenticationFilterRequirement(ActorType.DRIVER, TokenPurpose.ONBOARDING);
        }
        if (path.equals("/api/v1/vendor/auth/password/set")
                || path.equals("/api/v1/vendor/auth/account/delete")
                || path.equals("/api/v1/vendor/registration")) {
            return new ActorTypeAuthenticationFilterRequirement(ActorType.VENDOR_STAFF, TokenPurpose.ONBOARDING);
        }
        if (path.matches("/api/v1/customer/auth/verify-phone/.*")) {
            return new ActorTypeAuthenticationFilterRequirement(ActorType.CUSTOMER, TokenPurpose.PHONE_VERIFICATION);
        }
        if (path.startsWith("/api/v1/customer/")) {
            return new ActorTypeAuthenticationFilterRequirement(ActorType.CUSTOMER, TokenPurpose.ACCESS);
        }
        if (path.startsWith("/api/v1/driver/")) {
            return new ActorTypeAuthenticationFilterRequirement(ActorType.DRIVER, TokenPurpose.ACCESS);
        }
        if (path.startsWith("/api/v1/vendor/")) {
            return new ActorTypeAuthenticationFilterRequirement(ActorType.VENDOR_STAFF, TokenPurpose.ACCESS);
        }
        if (path.startsWith("/api/v1/admin/")) {
            return new ActorTypeAuthenticationFilterRequirement(ActorType.PLATFORM_ADMIN, TokenPurpose.ACCESS);
        }
        return null;
    }

    private void writeUnauthorized(HttpServletResponse response, InvalidCredentialsException failure) throws IOException {
        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
        response.setContentType(MediaType.APPLICATION_PROBLEM_JSON_VALUE);

        var body = new LinkedHashMap<String, Object>();
        body.put("type", "about:blank");
        body.put("title", "Invalid Credentials");
        body.put("status", 401);
        body.put("detail", failure.getMessage());
        body.put("code", failure instanceof SessionReplacedException ? SessionReplacedException.CODE : "INVALID_CREDENTIALS");

        response.getWriter().write(objectMapper.writeValueAsString(body));
    }

}
