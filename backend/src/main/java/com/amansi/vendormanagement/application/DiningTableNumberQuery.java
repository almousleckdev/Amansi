package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.DiningTableNumberReader;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.Collection;
import java.util.List;
import java.util.UUID;

@NamedInterface
@Service
public class DiningTableNumberQuery {

    private final DiningTableNumberReader reader;

    DiningTableNumberQuery(DiningTableNumberReader reader) {
        this.reader = reader;
    }

    public List<Integer> numbersOf(Collection<UUID> tableIds) {
        return reader.numbersOf(tableIds);
    }
}
