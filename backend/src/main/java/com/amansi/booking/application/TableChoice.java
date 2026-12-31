package com.amansi.booking.application;

import com.amansi.vendormanagement.application.BookableTable;

public record TableChoice(BookableTable table, boolean free, boolean proposed) {
}
