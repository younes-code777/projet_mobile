import 'dart:convert';
import 'dart:io';
import 'package:timezone/data/latest.dart' as tz;
import 'package:idara_rdv/data/datasources/demo_seed.dart';

void main(List<String> args) {
  tz.initializeTimeZones();
  final data = demoSeed(DateTime.now().toUtc())..remove('users');
  final file = File(args.isEmpty ? 'firebase/seed.json' : args.first);
  file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(data));
  stdout.writeln('Catalogue fictif exporté dans ${file.path}');
}
