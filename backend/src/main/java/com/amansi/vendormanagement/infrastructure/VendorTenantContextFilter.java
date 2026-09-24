package com.amansi.vendormanagement.infrastructure;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.vendormanagement.application.ResolvedVendorStaffActor;
import com.amansi.vendormanagement.application.VendorStaffActorContext;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.core.Ordered;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

/**
 * Must run after Spring Security's filter chain (which includes
 * {@code ActorTypeAuthenticationFilter}, populating {@link AuthenticatedActorContext}) so this
 * filter can read the resolved actor. Explicit lowest-precedence order rather than relying on the
 * implicit default, since getting this wrong silently breaks every tenant-scoped vendor endpoint.
 */
@Component
@Order(Ordered.LOWEST_PRECEDENCE)
public class VendorTenantContextFilter extends OncePerRequestFilter {

    private static final String AUTH_PATH_PREFIX = "/api/v1/vendor/auth/";
    private static final String SELF_PATH = "/api/v1/vendor/staff/me";
    private static final String SELF_PASSWORD_PATH = "/api/v1/vendor/staff/me/password";

    private final VendorStaffAccountAuthRepository accountRepository;

    public VendorTenantContextFilter(VendorStaffAccountAuthRepository accountRepository) {
        this.accountRepository = accountRepository;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        try {
            var account = AuthenticatedActorContext.current()
                .filter(token -> token.actorType() == ActorType.VENDOR_STAFF)
                .flatMap(token -> accountRepository.findById(token.accountId()))
                .filter(VendorStaffAccount::isActive);

            if (account.filter(VendorStaffAccount::mustChangePassword).isPresent() && !isAllowedWhilePasswordChangePending(request)) {
                rejectPendingPasswordChange(response);
                return;
            }

            account.ifPresent(this::applyContext);
            filterChain.doFilter(request, response);
        } finally {
            TenantContext.clear();
            VendorStaffActorContext.clear();
        }
    }

    private boolean isAllowedWhilePasswordChangePending(HttpServletRequest request) {
        var path = request.getRequestURI();
        return path.startsWith(AUTH_PATH_PREFIX)
            || (path.equals(SELF_PATH) && HttpMethod.GET.matches(request.getMethod()))
            || (path.equals(SELF_PASSWORD_PATH) && HttpMethod.POST.matches(request.getMethod()));
    }

    private void rejectPendingPasswordChange(HttpServletResponse response) throws IOException {
        response.setStatus(HttpStatus.FORBIDDEN.value());
        response.setContentType(MediaType.APPLICATION_PROBLEM_JSON_VALUE);
        response.getWriter().write(
            "{\"status\":403,\"detail\":\"You must change your temporary password before continuing.\","
                + "\"code\":\"PASSWORD_CHANGE_REQUIRED\"}");
    }

    private void applyContext(VendorStaffAccount account) {
        if (account.businessId() != null) {
            TenantContext.set(account.businessId());
        }
        VendorStaffActorContext.set(new ResolvedVendorStaffActor(account.id(), account.role()));
    }
}
