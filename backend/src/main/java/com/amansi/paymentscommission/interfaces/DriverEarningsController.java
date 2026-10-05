package com.amansi.paymentscommission.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.paymentscommission.application.DriverEarningsService;
import com.amansi.paymentscommission.application.DriverWithdrawalService;
import com.amansi.paymentscommission.domain.EarningsPeriod;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/driver/earnings")
public class DriverEarningsController {

    private static final int MAX_PAGE_SIZE = 50;

    private final DriverEarningsService earnings;
    private final DriverWithdrawalService withdrawals;

    public DriverEarningsController(DriverEarningsService earnings, DriverWithdrawalService withdrawals) {
        this.earnings = earnings;
        this.withdrawals = withdrawals;
    }

    @GetMapping("/summary")
    public DriverEarningsSummaryResponse summary(@RequestParam EarningsPeriod period) {
        return DriverEarningsSummaryResponse.from(
            earnings.summary(currentDriverId(), period),
            Money.of(withdrawals.minimumMinorUnits(), CurrencyCode.XOF));
    }

    @GetMapping("/transactions")
    public Page<DriverTransactionResponse> transactions(
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return earnings.transactions(currentDriverId(), PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(DriverTransactionResponse::from);
    }

    private static UUID currentDriverId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
