package com.amansi.booking.domain;

import com.amansi.sharedkernel.ReportPeriod;

import java.time.DayOfWeek;
import java.util.List;
import java.util.Map;

public interface BookingReportReader {

    BookingOutcomes outcomes(ReportPeriod period);

    Map<DayOfWeek, Long> peopleByWeekday(ReportPeriod period);

    List<PeakOfDay> peaks(ReportPeriod period);
}
