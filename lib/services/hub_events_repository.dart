import 'dart:convert';

import 'package:http/http.dart' as http;

/// Where the Federation Youth Hub lives, given at build time:
///
///     --dart-define=HUB_API_URL=https://…
///     --dart-define=HUB_APP_URL=https://…
///
/// Without both, the app shows no Hub events at all.
class HubEventsConfig {
  const HubEventsConfig({required this.apiUrl, required this.appUrl});

  static const fromEnvironment = HubEventsConfig(
    apiUrl: String.fromEnvironment('HUB_API_URL'),
    appUrl: String.fromEnvironment('HUB_APP_URL'),
  );

  final String apiUrl;
  final String appUrl;

  bool get isConfigured => _isSafe(apiUrl) && _isSafe(appUrl);

  /// HTTPS only, except a server on this machine during development.
  static bool _isSafe(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null || uri.host.isEmpty) return false;
    return uri.scheme == 'https' ||
        (uri.scheme == 'http' &&
            (uri.host == 'localhost' || uri.host == '127.0.0.1'));
  }

  String get _apiBase => apiUrl.replaceFirst(RegExp(r'/+$'), '');
  String get _appBase => appUrl.replaceFirst(RegExp(r'/+$'), '');

  /// The Hub's public list of upcoming events. No sign-in, no personal data.
  Uri get listUri => Uri.parse('$_apiBase/api/v1/public/events/discovery');

  /// The event's page in the Hub, where people register.
  Uri eventUri(String id) =>
      Uri.parse('$_appBase/#/events/${Uri.encodeComponent(id)}');
}

class HubEvent {
  const HubEvent({
    required this.id,
    required this.title,
    required this.venue,
    required this.countryName,
    required this.timezone,
    required this.firstDay,
    required this.lastDay,
    required this.localStart,
    required this.sessionDays,
  });

  final String id;
  final String title;
  final String venue;
  final String countryName;
  final String timezone;

  /// Days (`YYYY-MM-DD`) and start time on the event's own clock.
  final String firstDay;
  final String lastDay;
  final String localStart;

  /// The session days of a repeating event; empty otherwise.
  final List<String> sessionDays;

  bool get repeats => sessionDays.isNotEmpty;

  /// The day of the next session of a repeating event, else the first day.
  String nextDay(DateTime now) {
    if (!repeats) return firstDay;
    final today = now.toIso8601String().substring(0, 10);
    return sessionDays.firstWhere(
      (day) => day.compareTo(today) >= 0,
      orElse: () => sessionDays.last,
    );
  }

  static final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static HubEvent? fromMap(Map<String, Object?> map) {
    final id = map['id'];
    final title = map['title'];
    final venue = map['venue'];
    final countryName = map['countryName'];
    final timezone = map['timezone'];
    final firstDay = map['firstDay'];
    final lastDay = map['lastDay'];
    final localStart = map['localStart'];
    final sessionDays = map['sessionDays'];

    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        venue is! String ||
        countryName is! String ||
        timezone is! String ||
        firstDay is! String ||
        !_day.hasMatch(firstDay) ||
        lastDay is! String ||
        !_day.hasMatch(lastDay) ||
        localStart is! String) {
      return null;
    }

    return HubEvent(
      id: id,
      title: title,
      venue: venue,
      countryName: countryName,
      timezone: timezone,
      firstDay: firstDay,
      lastDay: lastDay,
      localStart: localStart,
      sessionDays: sessionDays is List
          ? sessionDays
                .whereType<String>()
                .where(_day.hasMatch)
                .toList(growable: false)
          : const [],
    );
  }
}

class HubEventsRepository {
  HubEventsRepository({
    this.config = HubEventsConfig.fromEnvironment,
    http.Client? client,
  }) : _client = client;

  final HubEventsConfig config;
  final http.Client? _client;

  /// The next upcoming public events (the Hub returns at most 20).
  /// Throws when the Hub cannot be reached or answers with something else.
  Future<List<HubEvent>> load() async {
    if (!config.isConfigured) {
      throw StateError('The Youth Hub is not configured');
    }
    final get = _client?.get ?? http.get;
    final response = await get(
      config.listUri,
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw StateError('Youth Hub answered ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw const FormatException('Unexpected Youth Hub answer');
    }
    return decoded
        .whereType<Map>()
        .map((item) => HubEvent.fromMap(Map<String, Object?>.from(item)))
        .nonNulls
        .toList(growable: false);
  }
}
