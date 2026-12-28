package com.amansi.platform.api;

import com.amansi.platform.correlation.CorrelationContext;
import com.amansi.platform.tenancy.MissingTenantContextException;
import jakarta.servlet.http.HttpServletRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.multipart.support.MissingServletRequestPartException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.servlet.resource.NoResourceFoundException;

import java.net.URI;
import java.time.Instant;
import java.util.Set;

@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Set<String> RESERVED_PROBLEM_FIELDS =
        Set.of("type", "title", "status", "detail", "instance", "code", "timestamp", "traceId");


    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    @ExceptionHandler(AccountNotFoundException.class)
    public ProblemDetail handleAccountNotFound(AccountNotFoundException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.NOT_FOUND, "Account Not Found", "ACCOUNT_NOT_FOUND", exception.getMessage());
    }

    @ExceptionHandler(DomainException.class)
    public ProblemDetail handleDomainException(DomainException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.UNPROCESSABLE_ENTITY, "Domain Rule Violated", exception.code(), exception.getMessage());
    }

    @ExceptionHandler(ResourceNotFoundException.class)
    public ProblemDetail handleResourceNotFound(ResourceNotFoundException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.NOT_FOUND, "Resource Not Found", "RESOURCE_NOT_FOUND", exception.getMessage());
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ProblemDetail handleValidationException(MethodArgumentNotValidException exception, HttpServletRequest request) {
        var problemDetail = problemDetail(request, HttpStatus.BAD_REQUEST, "Validation Failed", "VALIDATION_FAILED", "Validation failed");
        var errors = exception.getBindingResult().getFieldErrors().stream()
            .map(FieldError::getDefaultMessage)
            .toList();
        problemDetail.setProperty("errors", errors);
        return problemDetail;
    }

    @ExceptionHandler(RateLimitedException.class)
    public ProblemDetail handleRateLimited(RateLimitedException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.TOO_MANY_REQUESTS, "Rate Limited", "RATE_LIMITED", exception.getMessage());
    }

    @ExceptionHandler(PayloadTooLargeException.class)
    public ProblemDetail handlePayloadTooLarge(PayloadTooLargeException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.CONTENT_TOO_LARGE, "Payload Too Large", "PAYLOAD_TOO_LARGE", exception.getMessage());
    }

    @ExceptionHandler(ExpiredResourceException.class)
    public ProblemDetail handleExpiredResource(ExpiredResourceException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.GONE, "Resource Expired", "RESOURCE_EXPIRED", exception.getMessage());
    }

    @ExceptionHandler(InvalidCredentialsException.class)
    public ProblemDetail handleInvalidCredentials(InvalidCredentialsException exception, HttpServletRequest request) {
        var code = exception instanceof SessionReplacedException ? SessionReplacedException.CODE : "INVALID_CREDENTIALS";
        return problemDetail(request, HttpStatus.UNAUTHORIZED, "Invalid Credentials", code, exception.getMessage());
    }

    @ExceptionHandler(PasswordNotSetException.class)
    public ProblemDetail handlePasswordNotSet(PasswordNotSetException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.FORBIDDEN, "Password Not Set", "PASSWORD_NOT_SET", exception.getMessage());
    }

    @ExceptionHandler(AccountNotApprovedException.class)
    public ProblemDetail handleAccountNotApproved(AccountNotApprovedException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.FORBIDDEN, "Account Not Approved", "ACCOUNT_NOT_APPROVED", exception.getMessage());
    }

    @ExceptionHandler(AccountRemovedException.class)
    public ProblemDetail handleAccountRemoved(AccountRemovedException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.FORBIDDEN, "Account Removed", "ACCOUNT_REMOVED", exception.getMessage());
    }

    @ExceptionHandler(AccountLockedException.class)
    public ProblemDetail handleAccountLocked(AccountLockedException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.FORBIDDEN, "Account Locked", "ACCOUNT_LOCKED", exception.getMessage());
    }

    @ExceptionHandler(AccountBlockedException.class)
    public ProblemDetail handleAccountBlocked(AccountBlockedException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.FORBIDDEN, "Account Blocked", "ACCOUNT_BLOCKED", exception.getMessage());
    }

    @ExceptionHandler(AccountDeletedException.class)
    public ProblemDetail handleAccountDeleted(AccountDeletedException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.FORBIDDEN, "Account Deleted", "ACCOUNT_DELETED", exception.getMessage());
    }

    @ExceptionHandler(AuthorizationDeniedException.class)
    public ProblemDetail handleAuthorizationDenied(AuthorizationDeniedException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.FORBIDDEN, "Authorization Denied", "AUTHORIZATION_DENIED", exception.getMessage());
    }

    @ExceptionHandler(MissingTenantContextException.class)
    public ProblemDetail handleMissingTenantContext(MissingTenantContextException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.FORBIDDEN, "Not Linked To A Business", "MISSING_TENANT_CONTEXT", "this account is not linked to a business");
    }

    @ExceptionHandler(ConflictException.class)
    public ProblemDetail handleConflict(ConflictException exception, HttpServletRequest request) {
        var problem = problemDetail(request, HttpStatus.CONFLICT, "Conflict", exception.code(), exception.getMessage());
        exception.properties().forEach((name, value) -> {
            if (!RESERVED_PROBLEM_FIELDS.contains(name)) {
                problem.setProperty(name, value);
            }
        });
        return problem;
    }

    @ExceptionHandler(ProviderUnavailableException.class)
    public ProblemDetail handleProviderUnavailable(ProviderUnavailableException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.BAD_GATEWAY, "Bad Gateway", "PROVIDER_UNAVAILABLE", exception.getMessage());
    }

    @ExceptionHandler(FeatureUnavailableException.class)
    public ProblemDetail handleFeatureUnavailable(FeatureUnavailableException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.SERVICE_UNAVAILABLE, "Service Unavailable", exception.code(), exception.getMessage());
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ProblemDetail handleUnreadableBody(HttpMessageNotReadableException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.BAD_REQUEST, "Invalid Request", "INVALID_REQUEST", "the request body is missing or malformed");
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ProblemDetail handleDataIntegrityViolation(DataIntegrityViolationException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.CONFLICT, "Conflict", "CONFLICT", "the requested change conflicts with existing data");
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ProblemDetail handleIllegalArgument(IllegalArgumentException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.BAD_REQUEST, "Invalid Request", "INVALID_REQUEST", exception.getMessage());
    }

    @ExceptionHandler(MissingServletRequestParameterException.class)
    public ProblemDetail handleMissingParameter(MissingServletRequestParameterException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.BAD_REQUEST, "Invalid Request", "INVALID_REQUEST",
            "missing required parameter: " + exception.getParameterName());
    }

    @ExceptionHandler(MissingServletRequestPartException.class)
    public ProblemDetail handleMissingPart(MissingServletRequestPartException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.BAD_REQUEST, "Invalid Request", "INVALID_REQUEST",
            "missing required part: " + exception.getRequestPartName());
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ProblemDetail handleTypeMismatch(MethodArgumentTypeMismatchException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.BAD_REQUEST, "Invalid Request", "INVALID_REQUEST",
            "invalid value for parameter: " + exception.getName());
    }

    @ExceptionHandler(NoResourceFoundException.class)
    public ProblemDetail handleNoResourceFound(NoResourceFoundException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.NOT_FOUND, "Not Found", "NOT_FOUND", "no such resource");
    }

    @ExceptionHandler(Exception.class)
    public ProblemDetail handleUnexpected(Exception exception, HttpServletRequest request) {
        log.error("unhandled exception reached the API boundary", exception);
        return problemDetail(request, HttpStatus.INTERNAL_SERVER_ERROR, "Internal Server Error", "INTERNAL_ERROR", "an unexpected error occurred");
    }

    private ProblemDetail problemDetail(HttpServletRequest request, HttpStatus status, String title, String code, String detail) {
        var problemDetail = ProblemDetail.forStatusAndDetail(status, detail);
        problemDetail.setTitle(title);
        problemDetail.setInstance(URI.create(request.getRequestURI()));
        problemDetail.setProperty("code", code);
        problemDetail.setProperty("timestamp", Instant.now());
        CorrelationContext.current().ifPresent(traceId -> problemDetail.setProperty("traceId", traceId));
        return problemDetail;
    }
}
