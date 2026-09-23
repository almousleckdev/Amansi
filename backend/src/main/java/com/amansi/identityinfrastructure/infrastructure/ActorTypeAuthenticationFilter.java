package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.InvalidCredentialsException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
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
            var requirement = resolveRequirement(path);

            if (requirement == null) {
                filterChain.doFilter(request, response);
                return;
            }

            String authHeader = request.getHeader("Authorization");
            if (authHeader == null || !authHeader.startsWith("Bearer ")) {
                writeUnauthorized(response, "missing bearer token");
                return;
            }

            String token = authHeader.substring("Bearer ".length());
            var authenticated = tokenService.validateAccessToken(token, requirement.actorType(), requirement.purpose());
            AuthenticatedActorContext.set(authenticated);

            filterChain.doFilter(request, response);
        } catch (InvalidCredentialsException e) {
            writeUnauthorized(response, e.getMessage());
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    private Requirement resolveRequirement(String path) {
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
                || path.equals("/api/v1/driver/auth/password/set")
                || path.startsWith("/api/v1/driver/profile")) {
            return new Requirement(ActorType.DRIVER, TokenPurpose.ONBOARDING);
        }
        if (path.equals("/api/v1/vendor/auth/password/set")
                || path.equals("/api/v1/vendor/registration")) {
            return new Requirement(ActorType.VENDOR_STAFF, TokenPurpose.ONBOARDING);
        }
        if (path.matches("/api/v1/customer/auth/verify-phone/.*")) {
            return new Requirement(ActorType.CUSTOMER, TokenPurpose.PHONE_VERIFICATION);
        }
        if (path.startsWith("/api/v1/customer/")) {
            return new Requirement(ActorType.CUSTOMER, TokenPurpose.ACCESS);
        }
        if (path.startsWith("/api/v1/driver/")) {
            return new Requirement(ActorType.DRIVER, TokenPurpose.ACCESS);
        }
        if (path.startsWith("/api/v1/vendor/")) {
            return new Requirement(ActorType.VENDOR_STAFF, TokenPurpose.ACCESS);
        }
        if (path.startsWith("/api/v1/admin/")) {
            return new Requirement(ActorType.PLATFORM_ADMIN, TokenPurpose.ACCESS);
        }
        return null;
    }

    private void writeUnauthorized(HttpServletResponse response, String detail) throws IOException {
        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
        response.setContentType(MediaType.APPLICATION_PROBLEM_JSON_VALUE);

        var body = new LinkedHashMap<String, Object>();
        body.put("type", "about:blank");
        body.put("title", "Invalid Credentials");
        body.put("status", 401);
        body.put("detail", detail);

        response.getWriter().write(objectMapper.writeValueAsString(body));
    }

    private record Requirement(ActorType actorType, TokenPurpose purpose) {
    }
}
