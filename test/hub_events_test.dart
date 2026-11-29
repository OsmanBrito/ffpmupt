import 'dart:convert';

import 'package:ffpmupt/screens/hub_events_screen.dart';
import 'package:ffpmupt/services/hub_events_repository.dart';
import 'package:ffpmupt/settings/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _config = HubEventsConfig(
  apiUrl: 'https://api.example.test/',
  appUrl: 'https://hub.example.test',
);

Map<String, Object?> _event({
  String id = 'a1',
  String title = 'Winter workshop',
  List<String> sessionDays = const [],
}) => {
  'id': id,
  'title': title,
  'venue': 'Lisbon',
  'countryName': 'Portugal',
  'timezone': 'Europe/Lisbon',
  'firstDay': '2027-02-02',
  'lastDay': sessionDays.isEmpty ? '2027-02-04' : '2027-02-16',
  'localStart': '20:00',
  'sessionDays': sessionDays,
};

HubEventsRepository _repository(
  Future<http.Response> Function(http.Request) answer,
) => HubEventsRepository(config: _config, client: MockClient(answer));

http.Response _json(Object body) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  200,
  headers: {'content-type': 'application/json'},
);

Future<void> _show(
  WidgetTester tester,
  HubEventsRepository repository, {
  Future<bool> Function(Uri)? open,
}) async {
  final language = AppLanguageController(loadStoredLanguage: false);
  // The choice applies at once; saving it needs a device and may fail here.
  language.setLanguage(AppLanguage.english).ignore();
  await tester.pumpWidget(
    AppLanguageScope(
      controller: language,
      child: MaterialApp(
        home: HubEventsScreen(repository: repository, open: open),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('only HTTPS (or a local server) switches the Hub events on', () {
    expect(_config.isConfigured, isTrue);
    expect(const HubEventsConfig(apiUrl: '', appUrl: '').isConfigured, isFalse);
    expect(
      const HubEventsConfig(
        apiUrl: 'http://api.example.test',
        appUrl: 'https://hub.example.test',
      ).isConfigured,
      isFalse,
    );
    expect(
      const HubEventsConfig(
        apiUrl: 'http://localhost:3000',
        appUrl: 'http://127.0.0.1:5173',
      ).isConfigured,
      isTrue,
    );
    expect(
      _config.listUri.toString(),
      'https://api.example.test/api/v1/public/events/discovery',
    );
    expect(
      _config.eventUri('a1').toString(),
      'https://hub.example.test/#/events/a1',
    );
    for (final address in [
      'https://hub.example.test/',
      'https://hub.example.test/#',
      'https://hub.example.test/#/',
    ]) {
      expect(
        HubEventsConfig(
          apiUrl: _config.apiUrl,
          appUrl: address,
        ).eventUri('a1').toString(),
        'https://hub.example.test/#/events/a1',
        reason: address,
      );
    }
  });

  test(
    'the list is asked without credentials and bad items are skipped',
    () async {
      late http.Request sent;
      final events = await _repository((request) async {
        sent = request;
        return _json([
          _event(title: 'Konferenz für alle'),
          {'id': 'broken'},
          'noise',
        ]);
      }).load();

      expect(sent.headers.containsKey('authorization'), isFalse);
      expect(events.single.title, 'Konferenz für alle');
    },
  );

  test('an error answer is a failure, never an empty list', () {
    expect(
      _repository((_) async => http.Response('no', 503)).load(),
      throwsStateError,
    );
    expect(
      _repository((_) async => _json({'items': []})).load(),
      throwsFormatException,
    );
    // Every item unreadable: the answer changed, it is not "no events".
    expect(
      _repository(
        (_) async => _json([
          {'id': 'a1', 'name': 'renamed fields'},
        ]),
      ).load(),
      throwsFormatException,
    );
  });

  testWidgets('shows the events and opens one in the Hub', (tester) async {
    final opened = <Uri>[];
    await _show(
      tester,
      _repository(
        (_) async => _json([
          _event(),
          _event(
            id: 'b2',
            title: 'Weekly course',
            sessionDays: ['2027-02-02', '2027-02-09', '2027-02-16'],
          ),
        ]),
      ),
      open: (uri) async {
        opened.add(uri);
        return true;
      },
    );

    expect(
      find.textContaining('02/02/2027 – 04/02/2027, 20:00 (Lisbon)'),
      findsOneWidget,
    );
    expect(
      find.textContaining('02/02/2027 – 16/02/2027, 20:00 (Lisbon)'),
      findsOneWidget,
    );
    await tester.tap(find.text('Weekly course'));
    await tester.pumpAndSettle();
    expect(opened.single.toString(), 'https://hub.example.test/#/events/b2');
  });

  testWidgets('says when there is nothing to show', (tester) async {
    await _show(tester, _repository((_) async => _json([])));
    expect(find.text('No public events are planned yet.'), findsOneWidget);
  });

  testWidgets('a failure offers to try again', (tester) async {
    var calls = 0;
    await _show(
      tester,
      _repository((_) async {
        calls++;
        // Offline: the second request fails at once, before the next frame.
        if (calls == 2) throw http.ClientException('offline');
        return calls == 1 ? http.Response('no', 500) : _json([_event()]);
      }),
    );
    expect(find.text('The events could not be loaded.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('The events could not be loaded.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Winter workshop'), findsOneWidget);
  });
}
