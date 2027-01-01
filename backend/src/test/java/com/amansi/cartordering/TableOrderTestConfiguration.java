package com.amansi.cartordering;

import com.amansi.testsupport.FakePaymentProvider;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;

@TestConfiguration
class TableOrderTestConfiguration {

    @Bean
    @Primary
    FakePaymentProvider fakePaymentProvider() {
        return new FakePaymentProvider();
    }
}
