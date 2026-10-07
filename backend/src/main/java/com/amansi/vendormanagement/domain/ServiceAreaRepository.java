package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

public interface ServiceAreaRepository {

    Page<ServiceAreaView> search(ServiceAreaFilter filter, PageRequest pageRequest);
}
