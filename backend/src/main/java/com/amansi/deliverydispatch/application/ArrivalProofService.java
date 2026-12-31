package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.ArrivalProof;
import com.amansi.deliverydispatch.domain.ArrivalProofRepository;
import com.amansi.deliverydispatch.domain.CompletionResult;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platform.storage.ImageUpload;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.time.Duration;
import java.util.Optional;
import java.util.UUID;

@Service
public class ArrivalProofService {

    private static final String DOCUMENT_TYPE = "ARRIVAL_PROOF";
    private static final Duration PHOTO_LINK_LIFETIME = Duration.ofMinutes(5);

    private final DeliveryTaskRepository tasks;
    private final ArrivalProofRepository proofs;
    private final DeliveryCodeEntryRecorder codeEntry;
    private final DriverLocationStore locations;
    private final DocumentStorageService storage;
    private final DispatchPolicy policy;
    private final Clock clock;

    public ArrivalProofService(
            DeliveryTaskRepository tasks, ArrivalProofRepository proofs, DeliveryCodeEntryRecorder codeEntry,
            DriverLocationStore locations, DocumentStorageService storage, DispatchPolicy policy, Clock clock) {
        this.tasks = tasks;
        this.proofs = proofs;
        this.codeEntry = codeEntry;
        this.locations = locations;
        this.storage = storage;
        this.policy = policy;
        this.clock = clock;
    }

    @Transactional
    public CompletionResult completeWithProof(UUID driverId, UUID taskId, String code, MultipartFile photo) {
        ImageUpload.require(photo, "arrival photo");
        var task = tasks.findByIdForUpdate(taskId)
            .filter(found -> found.isAssignedTo(driverId))
            .orElseThrow(() -> new ResourceNotFoundException("delivery not found"));
        if (task.isDelivered()) {
            return CompletionResult.DELIVERED;
        }
        var now = clock.instant();
        var result = codeEntry.record(
            task, driverId, now, () -> task.completeWithProof(code, policy.maxCodeFailures(), now));
        if (result == CompletionResult.DELIVERED) {
            proofs.save(new ArrivalProof(
                taskId, task.businessId(), driverId, storage.uploadSensitive(taskId, DOCUMENT_TYPE, photo),
                distanceToCustomer(driverId, task), now));
        }
        return result;
    }

    @Transactional(readOnly = true)
    @RequiresPermission(Permission.DELIVERY_READ)
    public Optional<ArrivalProofView> proofOf(UUID taskId) {
        return proofs.findByTaskId(taskId).map(proof -> new ArrivalProofView(
            storage.signedUrlFor(proof.photoReference(), PHOTO_LINK_LIFETIME), proof.distanceMeters(),
            proof.recordedAt()));
    }

    private @Nullable Long distanceToCustomer(UUID driverId, DeliveryTask task) {
        return locations.positionOf(driverId)
            .map(position -> position.point().distanceMetersTo(task.dropoff().point()))
            .orElse(null);
    }
}
