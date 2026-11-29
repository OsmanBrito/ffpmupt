import 'package:ffpmupt/services/hub_events_repository.dart';
import 'package:ffpmupt/settings/app_language.dart';
import 'package:ffpmupt/settings/hub_events_strings.dart';
import 'package:ffpmupt/widgets/language_menu_button.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Upcoming public events from the Federation Youth Hub. Read only: details,
/// registration and payment stay in the Hub.
class HubEventsScreen extends StatefulWidget {
  const HubEventsScreen({super.key, this.repository, this.open, this.now});

  final HubEventsRepository? repository;

  /// Opens the event page; replaced in tests.
  final Future<bool> Function(Uri uri)? open;
  final DateTime Function()? now;

  @override
  State<HubEventsScreen> createState() => _HubEventsScreenState();
}

class _HubEventsScreenState extends State<HubEventsScreen> {
  late final HubEventsRepository _repository =
      widget.repository ?? HubEventsRepository();
  late Future<List<HubEvent>> _events = _repository.load();

  void _retry() => setState(() {
    _events = _repository.load();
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
                final now = (widget.now ?? DateTime.now)();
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
                              _when(event, language, strings, now),
                              [
                                event.venue,
                                event.countryName,
                              ].where((part) => part.isNotEmpty).join(' · '),
                              if (event.repeats) strings.weekly,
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

/// The date and the start time on the event's own clock, naming its city.
String _when(
  HubEvent event,
  AppLanguage language,
  HubEventsStrings strings,
  DateTime now,
) {
  String date(String day) {
    final [year, month, dayOfMonth] = day.split('-');
    return switch (language) {
      AppLanguage.korean => '$year.$month.$dayOfMonth',
      AppLanguage.german => '$dayOfMonth.$month.$year',
      _ => '$dayOfMonth/$month/$year',
    };
  }

  final city = event.timezone.split('/').last.replaceAll('_', ' ');
  final time = '${event.localStart} ($city)';
  if (event.repeats) {
    return '${strings.nextSession}: ${date(event.nextDay(now))}, $time';
  }
  final days = event.firstDay == event.lastDay
      ? date(event.firstDay)
      : '${date(event.firstDay)} – ${date(event.lastDay)}';
  return '$days, $time';
}
