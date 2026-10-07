package com.amansi.customeridentity.application;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.sharedkernel.Email;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@NamedInterface
@Service
public class CustomerProfileService {

    private static final Set<String> ACCEPTED_AVATAR_TYPES = Set.of("image/jpeg", "image/png", "image/webp");
    private static final String SELF_SERVICE_DELETE_REASON = "Deleted by customer";
    private static final String AVATAR_DOCUMENT_TYPE = "CUSTOMER_AVATAR";

    private final CustomerAccountRepository accountRepository;
    private final DocumentStorageService storageService;
    private final Clock clock;

    public CustomerProfileService(
            CustomerAccountRepository accountRepository, DocumentStorageService storageService, Clock clock) {
        this.accountRepository = accountRepository;
        this.storageService = storageService;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public CustomerAccount getProfile(UUID accountId) {
        return findAccount(accountId);
    }

    @Transactional(readOnly = true)
    public Map<UUID, CustomerSummary> summariesOf(Collection<UUID> accountIds) {
        var summaries = new HashMap<UUID, CustomerSummary>();
        accountRepository.findAllById(accountIds).forEach(account ->
            summaries.put(account.id(), new CustomerSummary(account.id(), account.name(), account.avatarUrl())));
        return summaries;
    }

    @Transactional(readOnly = true)
    public Map<UUID, String> avatarUrlsOf(Collection<UUID> accountIds) {
        var avatars = new HashMap<UUID, String>();
        summariesOf(accountIds).forEach((id, summary) -> {
            var avatarUrl = summary.avatarUrl();
            if (avatarUrl != null) {
                avatars.put(id, avatarUrl);
            }
        });
        return avatars;
    }

    @Transactional
    public CustomerAccount updateProfile(UUID accountId, @Nullable String name, @Nullable String email) {
        var account = findAccount(accountId);
        account.updateProfile(name, email == null || email.isBlank() ? null : Email.of(email));
        return accountRepository.save(account);
    }

    @Transactional
    public CustomerAccount replaceAvatar(UUID accountId, MultipartFile file) {
        if (file.isEmpty() || file.getContentType() == null || !ACCEPTED_AVATAR_TYPES.contains(file.getContentType())) {
            throw new DomainException("the avatar must be a JPG, PNG or WebP image");
        }
        var account = findAccount(accountId);
        account.attachAvatar(storageService.upload(accountId, AVATAR_DOCUMENT_TYPE, file));
        return accountRepository.save(account);
    }

    @Transactional
    public void deleteAccount(UUID accountId) {
        var account = findAccount(accountId);
        account.delete(SELF_SERVICE_DELETE_REASON, clock.instant());
        accountRepository.save(account);
    }

    private CustomerAccount findAccount(UUID accountId) {
        return accountRepository.findById(accountId)
            .orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
    }
}
