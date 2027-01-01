package com.amansi.vendormanagement.infrastructure;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.vendormanagement.application.CashPolicyService;
import com.amansi.vendormanagement.application.ResolvedVendorStaffActor;
import com.amansi.vendormanagement.application.VendorStaffActorContext;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.BusinessStatus;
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

@Component
@Order(Ordered.LOWEST_PRECEDENCE)
public class VendorTenantContextFilter extends OncePerRequestFilter {

    private static final String AUTH_PATH_PREFIX = "/api/v1/vendor/auth/";
    private static final String SELF_PATH = "/api/v1/vendor/staff/me";
    private static final String APPLICATION_PATH = "/api/v1/vendor/application";
    private static final String SELF_DELETE_PATH = "/api/v1/vendor/staff/me/delete";
    private static final String SELF_PASSWORD_PATH = "/api/v1/vendor/staff/me/password";

    private static final String LOCATIONS_PATH = "/api/v1/vendor/locations";
    private static final String PUSH_TOKEN_PATH = "/api/v1/vendor/devices/push-token";
    private static final String SUBSCRIPTION_PATH = "/api/v1/vendor/subscription";

    private final VendorStaffAccountAuthRepository accountRepository;
    private final BusinessRepository businessRepository;
    private final CashPolicyService cash;

    public VendorTenantContextFilter(
            VendorStaffAccountAuthRepository accountRepository, BusinessRepository businessRepository,
            CashPolicyService cash) {
        this.cash = cash;
        this.accountRepository = accountRepository;
        this.businessRepository = businessRepository;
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

            var businessStatus = account
                .filter(VendorStaffAccount::isLinkedToBusiness)
                .flatMap(linked -> businessRepository.findById(linked.businessId()))
                .map(Business::status);
            if (businessStatus.isPresent() && !isAllowedForStatus(request, businessStatus.get())) {
                rejectInactiveBusiness(response, businessStatus.get());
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
            || (path.equals(SELF_PASSWORD_PATH) && HttpMethod.POST.matches(request.getMethod()))
            || isSelfDeletion(request);
    }

    private boolean isSelfDeletion(HttpServletRequest request) {
        return request.getRequestURI().equals(SELF_DELETE_PATH) && HttpMethod.POST.matches(request.getMethod());
    }

    private boolean isAllowedForStatus(HttpServletRequest request, BusinessStatus status) {
        if (status == BusinessStatus.ACTIVE) {
            return true;
        }
        var path = request.getRequestURI();
        if (path.startsWith(AUTH_PATH_PREFIX) || (path.equals(SELF_PATH) && HttpMethod.GET.matches(request.getMethod()))
                || isSelfDeletion(request) || path.equals(PUSH_TOKEN_PATH)) {
            return true;
        }
        if (status == BusinessStatus.SUSPENDED && path.equals(SUBSCRIPTION_PATH) && HttpMethod.GET.matches(request.getMethod())) {
            return true;
        }
        if (status == BusinessStatus.REJECTED && path.equals(APPLICATION_PATH)) {
            return HttpMethod.GET.matches(request.getMethod()) || HttpMethod.PUT.matches(request.getMethod());
        }
        return status == BusinessStatus.PENDING_REVIEW
            && path.equals(LOCATIONS_PATH)
            && (HttpMethod.GET.matches(request.getMethod()) || HttpMethod.POST.matches(request.getMethod()));
    }

    private void rejectInactiveBusiness(HttpServletResponse response, BusinessStatus status) throws IOException {
        response.setStatus(HttpStatus.FORBIDDEN.value());
        response.setContentType(MediaType.APPLICATION_PROBLEM_JSON_VALUE);
        response.getWriter().write(
            "{\"status\":403,\"detail\":\"This business cannot use the vendor dashboard while its status is "
                + status.name() + ".\",\"code\":\"BUSINESS_" + status.name() + "\"}");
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
        VendorStaffActorContext.set(new ResolvedVendorStaffActor(account.id(), account.role(), cash.grantedTo(account)));
    }
}
