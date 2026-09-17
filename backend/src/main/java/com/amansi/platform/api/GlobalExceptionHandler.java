package com.amansi.platform.api;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(DomainException.class)
    public ProblemDetail handleDomainException(DomainException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.UNPROCESSABLE_ENTITY, exception.getMessage());
        problemDetail.setTitle("Domain Rule Violated");
        return problemDetail;
    }

    @ExceptionHandler(ResourceNotFoundException.class)
    public ProblemDetail handleResourceNotFound(ResourceNotFoundException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.NOT_FOUND, exception.getMessage());
        problemDetail.setTitle("Resource Not Found");
        return problemDetail;
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ProblemDetail handleValidationException(MethodArgumentNotValidException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(HttpStatus.BAD_REQUEST, "Validation failed");
        problemDetail.setTitle("Validation Failed");
        var errors = exception.getBindingResult().getFieldErrors().stream()
            .map(FieldError::getDefaultMessage)
            .toList();
        problemDetail.setProperty("errors", errors);
        return problemDetail;
    }

    @ExceptionHandler(RateLimitedException.class)
    public ProblemDetail handleRateLimited(RateLimitedException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.TOO_MANY_REQUESTS, exception.getMessage());
        problemDetail.setTitle("Rate Limited");
        return problemDetail;
    }

    @ExceptionHandler(ExpiredResourceException.class)
    public ProblemDetail handleExpiredResource(ExpiredResourceException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.GONE, exception.getMessage());
        problemDetail.setTitle("Resource Expired");
        return problemDetail;
    }

    @ExceptionHandler(InvalidCredentialsException.class)
    public ProblemDetail handleInvalidCredentials(InvalidCredentialsException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.UNAUTHORIZED, exception.getMessage());
        problemDetail.setTitle("Invalid Credentials");
        return problemDetail;
    }

    @ExceptionHandler(AccountNotApprovedException.class)
    public ProblemDetail handleAccountNotApproved(AccountNotApprovedException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.FORBIDDEN, exception.getMessage());
        problemDetail.setTitle("Account Not Approved");
        return problemDetail;
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ProblemDetail handleDataIntegrityViolation(DataIntegrityViolationException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.CONFLICT, "the requested change conflicts with existing data");
        problemDetail.setTitle("Conflict");
        return problemDetail;
    }
}
