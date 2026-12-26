import 'dart:convert';
import 'dart:math';
import '../config/app_config.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

DateTime? demoInstant;
DateTime nowUtc() => AppConfig.isDemo && demoInstant != null
    ? demoInstant!
    : DateTime.now().toUtc();
void advanceDemoClock(DateTime? instant) {
  if (AppConfig.isDemo) demoInstant = instant?.toUtc();
}

tz.Location get oujda => tz.getLocation('Africa/Casablanca');
tz.TZDateTime localTime(DateTime date) => tz.TZDateTime.from(date, oujda);
String displayDate(DateTime date, [String locale = 'fr']) =>
    DateFormat('EEE d MMM • HH:mm', locale).format(localTime(date));
String opaqueId() => base64Url
    .encode(List.generate(24, (_) => Random.secure().nextInt(256)))
    .replaceAll('=', '');
String occupancyId(DateTime date) =>
    (date.toUtc().millisecondsSinceEpoch ~/ 1800000).toString();
