package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.FeastCalendarService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/vendor/feasts")
public class VendorFeastController {

    private final FeastCalendarService calendar;

    public VendorFeastController(FeastCalendarService calendar) {
        this.calendar = calendar;
    }

    @GetMapping
    public List<FeastResponse> list() {
        return calendar.notOver().stream().map(FeastResponse::from).toList();
    }
}
