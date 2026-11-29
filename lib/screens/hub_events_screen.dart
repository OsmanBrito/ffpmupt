import 'package:ffpmupt/services/hub_events_repository.dart';
import 'package:ffpmupt/settings/app_language.dart';
import 'package:ffpmupt/settings/hub_events_strings.dart';
import 'package:ffpmupt/widgets/language_menu_button.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Upcoming public events from the Federation Youth Hub. Read only: details,
/// registration and payment stay in the Hub.
class HubEventsScreen extends StatefulWidget {
  const HubEventsScreen({super.key, this.repository, this.open});

  final HubEventsRepository? repository;

  /// Opens the event page; replaced in tests.
  final Future<bool> Function(Uri uri)? open;

  @override
  State<HubEventsScreen> createState() => _HubEventsScreenState();
}

class _HubEventsScreenState extends State<HubEventsScreen> {
  late final HubEventsRepository _repository =
      widget.repository ?? HubEventsRepository();
  late Future<List<HubEvent>> _events = _load();

  /// The error is shown by the FutureBuilder, which may start listening only
  /// on the next frame; until then it must not count as unhandled.
  Future<List<HubEvent>> _load() => _repository.load()..ignore();

  void _retry() => setState(() {
    _events = _load();
  });

  Future<void> _openEvent(HubEvent event, HubEventsStrings strings) async {
    final open =
        widget.open ??
        (Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
    var opened = false;
    try {
      opened = await open(_repository.config.eventUri(event.id));
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.openFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLanguageScope.watch(context).language;
    final strings = HubEventsStrings.of(language);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.title),
        actions: const [LanguageMenuButton(), SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: FutureBuilder<List<HubEvent>>(
              future: _events,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(strings.error, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _retry,
                          icon: const Icon(Icons.refresh),
                          label: Text(strings.retry),
                        ),
                      ],
                    ),
                  );
                }
                final events = snapshot.data!;
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(strings.intro),
                    const SizedBox(height: 16),
                    if (events.isEmpty) Text(strings.empty),
                    for (final event in events)
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: const Icon(Icons.event_outlined),
                          title: Text(event.title),
                          subtitle: Text(
                            [
                              _when(event, language),
                              [
                                event.venue,
                                event.countryName,
                              ].where((part) => part.isNotEmpty).join(' · '),
                              if (event.repeats) strings.severalSessions,
                            ].join('\n'),
                          ),
                          trailing: const Icon(Icons.open_in_new),
                          onTap: () => _openEvent(event, strings),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The date (a range for longer events and series) and the start time on the
/// event's own clock, naming its city. No "next session": the Hub sends days,
/// and this device's clock may be on another day than the event's.
String _when(HubEvent event, AppLanguage language) {
  String date(String day) {
    final [year, month, dayOfMonth] = day.split('-');
    return switch (language) {
      AppLanguage.korean => '$year.$month.$dayOfMonth',
      AppLanguage.german => '$dayOfMonth.$month.$year',
      _ => '$dayOfMonth/$month/$year',
    };
  }

  final first = event.repeats ? event.sessionDays.first : event.firstDay;
  final last = event.repeats ? event.sessionDays.last : event.lastDay;
  final days = first == last ? date(first) : '${date(first)} – ${date(last)}';
  final city = event.timezone.split('/').last.replaceAll('_', ' ');
  return '$days, ${event.localStart} ($city)';
}
