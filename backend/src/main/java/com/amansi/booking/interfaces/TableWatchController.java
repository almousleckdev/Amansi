package com.amansi.booking.interfaces;

import com.amansi.booking.application.TableWatchService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/table-watches")
public class TableWatchController {

    private final TableWatchService watches;

    TableWatchController(TableWatchService watches) {
        this.watches = watches;
    }

    @GetMapping
    public List<TableWatchResponse> list() {
        return watches.list().stream().map(TableWatchResponse::from).toList();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public TableWatchResponse watch(@Valid @RequestBody TableWatchRequest request) {
        return TableWatchResponse.from(watches.watch(currentCustomerId(), request.toWatch()));
    }

    @DeleteMapping("/{watchId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void stop(@PathVariable UUID watchId) {
        watches.stop(watchId);
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
