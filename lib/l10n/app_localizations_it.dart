// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Podcasks';

  @override
  String get podcast => 'podcast';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pausa';

  @override
  String get skip => 'Salta';

  @override
  String get markAsFinished => 'Segna come ascoltato';

  @override
  String get cancelProgress => 'Cancella progressi';

  @override
  String get follow => 'Segui';

  @override
  String following(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seguiti',
      one: 'Seguito',
    );
    return '$_temp0';
  }

  @override
  String get finished => 'Ascoltato';

  @override
  String get listening => 'Tutti';

  @override
  String get started => 'Iniziato';

  @override
  String get welcome => 'ciao!';

  @override
  String get notListeningMessage => 'non stai ancora ascoltando nulla';

  @override
  String get notFavouritesMessage => 'non hai ancora preferiti';

  @override
  String get favourites => 'Preferiti';

  @override
  String get bohEmoji => '¯\\_(ツ)_/¯';

  @override
  String get explorePodcasts => 'Esplora podcast';

  @override
  String get markAllFinished => 'Segna tutti come ascoltati';

  @override
  String markAllFinishedMessage(Object title) {
    return 'Segnare tutti gli episodi di $title come ascoltati?';
  }

  @override
  String get confirm => 'Conferma';

  @override
  String get deleteProgress => 'Elimina progressi';

  @override
  String deleteProgressMessage(Object title) {
    return 'Sei sicur* di voler eliminare tutti i progressi di $title?';
  }

  @override
  String get delete => 'Elimina';

  @override
  String deleteEpisodeMessage(Object title) {
    return 'Are you sure you want to delete $title?';
  }

  @override
  String get deleteAllEmoji => '\"ಠ_ಠ';

  @override
  String searchIn(Object podcast) {
    return 'Cerca in $podcast';
  }

  @override
  String get error => 'Errore';

  @override
  String get olderFirst => 'Meno recenti';

  @override
  String get newerFirst => 'Più recenti';

  @override
  String get cancel => 'Annulla';

  @override
  String get searchFilters => 'Filtri di ricerca';

  @override
  String get region => 'regione:';

  @override
  String get genre => 'genere:';

  @override
  String get ok => 'Ok';

  @override
  String get searchOrRssHint => 'Cerca / RSS';

  @override
  String get noResults => 'ops, non ho trovato niente';

  @override
  String get noResultsEmoji => '(◡︵◡)';

  @override
  String get share => 'Condividi';

  @override
  String get download => 'Download';

  @override
  String get all => 'Tutti';

  @override
  String get arts => 'Arte';

  @override
  String get business => 'Business';

  @override
  String get comedy => 'Commedia';

  @override
  String get education => 'Educazione';

  @override
  String get fiction => 'Narrativa';

  @override
  String get government => 'Governo';

  @override
  String get healthFitness => 'Salute & Fitness';

  @override
  String get history => 'Storia';

  @override
  String get kidsFamily => 'Bambini & Famiglia';

  @override
  String get leisure => 'Intrattenimento';

  @override
  String get music => 'Musica';

  @override
  String get news => 'News';

  @override
  String get religionSpirituality => 'Religione & Spiritualità';

  @override
  String get science => 'Scienze';

  @override
  String get societyCulture => 'Società & Cultura';

  @override
  String get sports => 'Sport';

  @override
  String get tvFilm => 'TV & Film';

  @override
  String get technology => 'Tecnologia';

  @override
  String get trueCrime => 'True Crime';

  @override
  String get addToQueue => 'Aggiungi alla coda';

  @override
  String get removeFromQueue => 'Rimuovi dalla coda';

  @override
  String get addedToQueue => 'aggiunto alla coda';

  @override
  String get alreadyInQueue => 'già presente nella coda';

  @override
  String get clearAll => 'cancella';

  @override
  String get nextInQueue => 'Prossimi in coda:';

  @override
  String get emptyQueue => 'coda vuota';

  @override
  String get searchHint => 'Cerca / RSS';

  @override
  String get importOpml => 'Importa Backup';

  @override
  String get exportOpml => 'Esporta Backup';

  @override
  String get importTitle => 'Conferma Importazione';

  @override
  String get import => 'Importa';

  @override
  String importMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '$count elementi',
    );
    return 'Vuoi veramente aggiungere $_temp0 ai preferiti?';
  }

  @override
  String get selectBackupLocation => 'Scegli dove salvare il backup:';

  @override
  String get backupSavedSuccessfully => 'Backup salvato con successo';

  @override
  String get pleaseWait => 'Attendere...';

  @override
  String get settings => 'Impostazioni';

  @override
  String get downloadAll => 'Scarica tutti';

  @override
  String get stopDownloads => 'Interrompi download';

  @override
  String get stop => 'Interrompi';

  @override
  String downloadMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodi',
      one: '$count episoio',
    );
    return 'Vuoi veramente scaricare $_temp0?';
  }

  @override
  String get stopMessage =>
      'Vuoi veramente interrompere tutti i download in corso?';

  @override
  String get hide => 'nascondi';

  @override
  String get readMore => 'leggi di più';

  @override
  String get added => 'Aggiunti';

  @override
  String get nothingToImport => 'Niente di nuovo da importare';

  @override
  String get sync => 'Aggiorna';

  @override
  String get home => 'Home';

  @override
  String get explore => 'Esplora';

  @override
  String get downloads => 'Download';

  @override
  String get downloadsDir => 'Cartella download';

  @override
  String get selectDownloadsDir =>
      'Scegli una cartella in cui cercare file MP3.';

  @override
  String get changeDownloadsDir => 'Cambia cartella download';

  @override
  String get newEpisodesTitle => 'Ci sono nuovi episodi!';

  @override
  String andOthers(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ', e altri $count',
      one: ', e un altro',
    );
    return '$_temp0';
  }

  @override
  String get notificationChannelName => 'Sincronizzazione Podcasks';

  @override
  String get notificationChannelDescription =>
      'Canale di notifica per la sincronizzazione degli episodi';

  @override
  String get notificationGroupName => 'Notifiche Podcasks';

  @override
  String get unknownPlayerError => 'Errore sconosciuto del lettore';

  @override
  String get playbackInterrupted => 'Riproduzione interrotta';

  @override
  String anErrorOccurred(Object error) {
    return 'Si è verificato un errore: $error';
  }

  @override
  String get todo => 'DA FARE';

  @override
  String get appearance => 'Aspetto';

  @override
  String get dynamicColor => 'Colore dinamico';

  @override
  String get dynamicColorDescription => 'Usa i colori di sistema (Android 12+)';

  @override
  String get backup => 'Backup';

  @override
  String get syncTitle => 'Sincronizzazione';

  @override
  String get syncFrequency => 'Frequenza sincronizzazione';

  @override
  String get syncFrequencyDescription =>
      'Ogni quanto tempo l\'app controlla la presenza di nuovi episodi in background';

  @override
  String get hour => 'ora';

  @override
  String get hours => 'ore';

  @override
  String get day => 'giorno';

  @override
  String get country => 'Nazione';

  @override
  String get language => 'Lingua';

  @override
  String get storage => 'Archiviazione';

  @override
  String get downloadDirectory => 'Cartella Download';

  @override
  String get defaultPath => 'Predefinita (interna app)';

  @override
  String get newThisWeek => 'Novità della settimana';

  @override
  String get seeAll => 'Vedi tutti';

  @override
  String get inProgress => 'In corso';

  @override
  String get upNext => 'Prossimo';

  @override
  String get caughtUp => 'In pari';

  @override
  String get playing => 'In riproduzione';
}
