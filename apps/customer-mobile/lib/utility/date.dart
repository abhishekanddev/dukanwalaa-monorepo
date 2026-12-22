import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

//21:00 PM | Thursday | 29 August 2024
String toDateFromTimeStamp(int timeStamp, {format}) {
  var date = DateTime.fromMillisecondsSinceEpoch(timeStamp);
  final DateFormat formatter =
      DateFormat(format ?? 'hh:mm a | EEEE | d MMMM y');
  return formatter.format(date);
}

String addDaysInTimeStamp(int timeStamp) {
  var date = DateTime.fromMillisecondsSinceEpoch(timeStamp);
  date = date.add(const Duration(days: 2));
  final DateFormat formatter = DateFormat('hh:mm a | EEEE | d MMMM y');
  return formatter.format(date);
}

DateTime toDateTimeFromTimeStamp(timeStamp){
  return DateTime.fromMillisecondsSinceEpoch(timeStamp);
}

Widget countDownTimer(int durationTimestamp) {
  var dateTime = DateTime.fromMillisecondsSinceEpoch(durationTimestamp);
  if (dateTime.isBefore(DateTime.now())) {
    return boldDynamic('Delivery time is over');
  } else {
    return TweenAnimationBuilder<Duration>(
        duration: DateTime.fromMillisecondsSinceEpoch(durationTimestamp)
            .difference(DateTime.now()),
        tween: Tween(
            begin: DateTime.fromMillisecondsSinceEpoch(durationTimestamp)
                .difference(DateTime.now()),
            end: Duration.zero),
        onEnd: () {
          kPrint('Timer ended');
        },
        builder: (BuildContext context, Duration value, Widget? child) {
          final days = value.inDays % 24;
          final hours = value.inHours % 24;
          final minutes = value.inMinutes % 60;
          final seconds = value.inSeconds % 60;
          return boldDynamic('${days}d : ${hours}h : ${minutes}m : ${seconds}s',
              textAlign: TextAlign.center, textSize: 17.sp);
        });
  }
}


int getCurrentTimeStamp() => DateTime.timestamp().millisecondsSinceEpoch;

// Helper: Returns day name based on DateTime.weekday.
// Note: DateTime.weekday returns 1 (Monday) ... 7 (Sunday). We use modulo 7 to map Sunday to index 0.
String getDayName(int weekday) {
  List<String> days = [
    "Sunday",
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday"
  ];
  return days[weekday % 7];
}

// Helper: Returns the timing rule for a given day; falls back to "All" if none found.
OrderAcceptanceTiming?  getTimingForDay(String day) {
  List<OrderAcceptanceTiming> timings =
      UserConstant.currentVendor.orderAcceptanceTimings ?? [];
  // Look for a rule specific to the day.
  for (var timing in timings) {
    if (timing.day == day) {
      return timing;
    }
  }
  // Fallback to the "All" rule.
  for (var timing in timings) {
    if (timing.day == "All") {
      return timing;
    }
  }
  return null;
}

// Helper: Adjusts a time (parsed from a string) to the given date.
DateTime adjustTimeToDate(DateTime time, DateTime date) {
  return DateTime(
      date.year, date.month, date.day, time.hour, time.minute, time.second);
}