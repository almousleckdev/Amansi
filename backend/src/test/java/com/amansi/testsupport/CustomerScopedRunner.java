package com.amansi.testsupport;

import com.amansi.customeridentity.application.CustomerScoped;
import org.springframework.transaction.annotation.Transactional;

import java.util.function.Supplier;

public class CustomerScopedRunner {

    @CustomerScoped
    @Transactional
    public <T> T run(Supplier<T> work) {
        return work.get();
    }
}
