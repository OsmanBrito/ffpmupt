import 'package:ffpmupt/settings/app_language.dart';

/// Copy for the Youth Hub events. Event titles stay as their organisers wrote
/// them.
class HubEventsStrings {
  const HubEventsStrings({
    required this.title,
    required this.subtitle,
    required this.intro,
    required this.empty,
    required this.error,
    required this.retry,
    required this.openFailed,
    required this.nextSession,
    required this.weekly,
  });

  final String title;
  final String subtitle;
  final String intro;
  final String empty;
  final String error;
  final String retry;
  final String openFailed;
  final String nextSession;
  final String weekly;

  static HubEventsStrings of(AppLanguage language) => switch (language) {
    AppLanguage.portuguese => _portuguese,
    AppLanguage.brazilian => _brazilian,
    AppLanguage.english => _english,
    AppLanguage.spanish => _spanish,
    AppLanguage.german => _german,
    AppLanguage.italian => _italian,
    AppLanguage.french => _french,
    AppLanguage.korean => _korean,
  };

  static const _portuguese = HubEventsStrings(
    title: 'Eventos da Europa',
    subtitle: 'Encontros e workshops do Youth Hub',
    intro:
        'Próximos eventos abertos a todos. Toca num evento para ver os detalhes e inscrever-te no Youth Hub.',
    empty: 'Ainda não há eventos públicos marcados.',
    error: 'Não foi possível carregar os eventos.',
    retry: 'Tentar novamente',
    openFailed: 'Não foi possível abrir a página do evento.',
    nextSession: 'Próxima sessão',
    weekly: 'Várias sessões',
  );

  static const _brazilian = HubEventsStrings(
    title: 'Eventos da Europa',
    subtitle: 'Encontros e workshops do Youth Hub',
    intro:
        'Próximos eventos abertos a todos. Toque em um evento para ver os detalhes e se inscrever no Youth Hub.',
    empty: 'Ainda não há eventos públicos marcados.',
    error: 'Não foi possível carregar os eventos.',
    retry: 'Tentar novamente',
    openFailed: 'Não foi possível abrir a página do evento.',
    nextSession: 'Próxima sessão',
    weekly: 'Várias sessões',
  );

  static const _english = HubEventsStrings(
    title: 'Events in Europe',
    subtitle: 'Gatherings and workshops from the Youth Hub',
    intro:
        'Upcoming events open to everyone. Tap an event to see the details and register on the Youth Hub.',
    empty: 'No public events are planned yet.',
    error: 'The events could not be loaded.',
    retry: 'Try again',
    openFailed: 'The event page could not be opened.',
    nextSession: 'Next session',
    weekly: 'Several sessions',
  );

  static const _spanish = HubEventsStrings(
    title: 'Eventos en Europa',
    subtitle: 'Encuentros y talleres del Youth Hub',
    intro:
        'Próximos eventos abiertos a todos. Toca un evento para ver los detalles e inscribirte en el Youth Hub.',
    empty: 'Todavía no hay eventos públicos programados.',
    error: 'No se pudieron cargar los eventos.',
    retry: 'Reintentar',
    openFailed: 'No se pudo abrir la página del evento.',
    nextSession: 'Próxima sesión',
    weekly: 'Varias sesiones',
  );

  static const _german = HubEventsStrings(
    title: 'Veranstaltungen in Europa',
    subtitle: 'Treffen und Workshops aus dem Youth Hub',
    intro:
        'Kommende Veranstaltungen, die allen offenstehen. Tippe auf eine Veranstaltung, um Details zu sehen und dich im Youth Hub anzumelden.',
    empty: 'Noch keine öffentlichen Veranstaltungen geplant.',
    error: 'Die Veranstaltungen konnten nicht geladen werden.',
    retry: 'Erneut versuchen',
    openFailed: 'Die Veranstaltungsseite konnte nicht geöffnet werden.',
    nextSession: 'Nächste Sitzung',
    weekly: 'Mehrere Sitzungen',
  );

  static const _italian = HubEventsStrings(
    title: 'Eventi in Europa',
    subtitle: 'Incontri e workshop dello Youth Hub',
    intro:
        'Prossimi eventi aperti a tutti. Tocca un evento per vedere i dettagli e iscriverti sullo Youth Hub.',
    empty: 'Non ci sono ancora eventi pubblici in programma.',
    error: 'Impossibile caricare gli eventi.',
    retry: 'Riprova',
    openFailed: 'Impossibile aprire la pagina dell’evento.',
    nextSession: 'Prossima sessione',
    weekly: 'Più sessioni',
  );

  static const _french = HubEventsStrings(
    title: 'Événements en Europe',
    subtitle: 'Rencontres et ateliers du Youth Hub',
    intro:
        'Prochains événements ouverts à tous. Touchez un événement pour voir les détails et vous inscrire sur le Youth Hub.',
    empty: 'Aucun événement public n’est encore prévu.',
    error: 'Impossible de charger les événements.',
    retry: 'Réessayer',
    openFailed: 'Impossible d’ouvrir la page de l’événement.',
    nextSession: 'Prochaine séance',
    weekly: 'Plusieurs séances',
  );

  static const _korean = HubEventsStrings(
    title: '유럽 행사',
    subtitle: 'Youth Hub의 모임과 워크숍',
    intro: '누구나 참여할 수 있는 다가오는 행사입니다. 행사를 눌러 자세한 내용을 보고 Youth Hub에서 신청하세요.',
    empty: '아직 예정된 공개 행사가 없습니다.',
    error: '행사를 불러올 수 없습니다.',
    retry: '다시 시도',
    openFailed: '행사 페이지를 열 수 없습니다.',
    nextSession: '다음 모임',
    weekly: '여러 차례 진행',
  );
}
