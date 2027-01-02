package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.ChannelSales;
import com.amansi.cartordering.domain.DailyPoint;
import com.amansi.cartordering.domain.HourlyCell;
import com.amansi.cartordering.domain.LocationSales;
import com.amansi.cartordering.domain.ProductSales;
import com.amansi.cartordering.domain.SalesFigures;
import com.amansi.sharedkernel.ReportPeriod;

import java.util.List;

public record SalesReportsSales(
    ReportPeriod period, SalesFigures current, SalesFigures previous, ChannelSales delivery, ChannelSales table,
    List<DailyPoint> daily,
    List<ProductSales> topProducts, List<HourlyCell> hourly, List<LocationSales> locations) {
}
