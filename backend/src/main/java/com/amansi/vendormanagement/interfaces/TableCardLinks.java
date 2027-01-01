package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.TableCode;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Component
class TableCardLinks {

    private final String baseUrl;

    TableCardLinks(@Value("${amansi.table-cards.link-base-url:https://naddinaexpress.com/t}") String baseUrl) {
        this.baseUrl = baseUrl;
    }

    String linkTo(TableCode code) {
        return baseUrl + "/" + code.value();
    }
}
