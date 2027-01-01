package com.amansi.promotions.application;

import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.promotions.domain.Feast;
import com.amansi.promotions.domain.FeastRepository;
import com.amansi.platform.api.ResourceNotFoundException;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class AdminFeastService {

    private static final String RESOURCE = "Feast";

    private final FeastRepository feasts;
    private final AdminActionAuditor auditor;
    private final Clock clock;

    public AdminFeastService(FeastRepository feasts, AdminActionAuditor auditor, Clock clock) {
        this.feasts = feasts;
        this.auditor = auditor;
        this.clock = clock;
    }

    @RequiresPermission(Permission.PROMOTION_READ)
    public List<Feast> all() {
        return feasts.findAll();
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Feast add(String name, @Nullable LocalDate startsOn, @Nullable LocalDate endsOn) {
        var now = clock.instant();
        var feast = Feast.add(name, startsOn, endsOn, auditor.requireAdminId(), now);
        feasts.insert(feast, now);
        return recorded("FEAST_ADDED", feast);
    }

    @RequiresPermission(Permission.PROMOTION_MANAGE)
    public Feast change(UUID id, String name, @Nullable LocalDate startsOn, @Nullable LocalDate endsOn) {
        var now = clock.instant();
        var feast = feasts.findById(id).orElseThrow(() -> new ResourceNotFoundException("feast not found"))
            .change(name, startsOn, endsOn, auditor.requireAdminId(), now);
        feasts.update(feast, now);
        return recorded("FEAST_CHANGED", feast);
    }

    private Feast recorded(String action, Feast feast) {
        var dates = feast.startsOn() == null ? "no date" : feast.startsOn() + " to " + feast.endsOn();
        auditor.record(action, RESOURCE, feast.id().toString(), feast.name() + ": " + dates);
        return feast;
    }
}
