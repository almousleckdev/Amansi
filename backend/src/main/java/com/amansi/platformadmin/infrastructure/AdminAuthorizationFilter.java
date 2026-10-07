package com.amansi.platformadmin.infrastructure;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.EnumSet;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * Resolves the authenticated Platform Admin's effective permission set (the union of every
 * granted role's permissions) once per request, mirroring
 * {@code VendorTenantContextFilter}'s shape and its ordering requirement — must run after
 * {@code ActorTypeAuthenticationFilter} has populated {@link AuthenticatedActorContext}.
 */
@Component
@Order(Ordered.LOWEST_PRECEDENCE)
public class AdminAuthorizationFilter extends OncePerRequestFilter {

    private final AdminUserRepository adminUserRepository;
    private final RoleRepository roleRepository;

    public AdminAuthorizationFilter(AdminUserRepository adminUserRepository, RoleRepository roleRepository) {
        this.adminUserRepository = adminUserRepository;
        this.roleRepository = roleRepository;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        try {
            AuthenticatedActorContext.current()
                .filter(token -> token.actorType() == ActorType.PLATFORM_ADMIN)
                .flatMap(token -> adminUserRepository.findById(token.accountId()))
                .filter(admin -> admin.isActive())
                .ifPresent(admin -> {
                    Set<Permission> permissions = admin.roleIds().stream()
                        .flatMap(roleId -> roleRepository.findById(roleId).stream())
                        .flatMap(role -> role.permissions().stream())
                        .collect(Collectors.toCollection(() -> EnumSet.noneOf(Permission.class)));
                    AdminActorContext.set(new ResolvedAdminActor(admin.id(), permissions));
                });

            filterChain.doFilter(request, response);
        } finally {
            AdminActorContext.clear();
        }
    }
}
