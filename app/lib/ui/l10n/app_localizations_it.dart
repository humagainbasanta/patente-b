// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Patente Italiano';

  @override
  String get navLearn => 'Studia';

  @override
  String get navReview => 'Ripassa';

  @override
  String get navDictionary => 'Dizionario';

  @override
  String get navExam => 'Esame';

  @override
  String get navProgress => 'Progressi';

  @override
  String get navSettingsTooltip => 'Impostazioni';

  @override
  String navDueBadgeSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count schede da ripassare',
      one: '1 scheda da ripassare',
    );
    return '$_temp0';
  }

  @override
  String get draftBadgeLabel => 'Bozza – non revisionata';

  @override
  String get draftDialogTitle => 'Contenuto di studio in bozza';

  @override
  String get draftDialogBody =>
      'Questo contenuto è una bozza di studio e non è ancora stato verificato da un revisore linguistico e di teoria stradale. Verifica sempre le regole con fonti ufficiali.';

  @override
  String get draftDialogClose => 'Chiudi';

  @override
  String get fallbackEnglishChip => 'Inglese (traduzione in sospeso)';

  @override
  String get fallbackEnglishSemantics =>
      'Mostrato in inglese perché la traduzione non è ancora disponibile';

  @override
  String get audioListenLabel => 'Ascolta';

  @override
  String get audioSlowLabel => 'Lento 0,75×';

  @override
  String get audioStopLabel => 'Ferma';

  @override
  String get audioListenSemantics =>
      'Riproduci la pronuncia italiana a velocità normale';

  @override
  String get audioSlowSemantics =>
      'Riproduci la pronuncia italiana a velocità lenta 0,75×';

  @override
  String get audioStopSemantics => 'Ferma la riproduzione audio';

  @override
  String get audioSpeakingAnnouncement => 'Riproduzione pronuncia italiana';

  @override
  String get audioUnavailableTitle => 'Voce italiana offline non disponibile';

  @override
  String get audioUnavailableSubtitle =>
      'Puoi continuare a studiare con il testo oppure installare una voce italiana offline nelle Impostazioni Android.';

  @override
  String get audioInstallGuideButton => 'Come installare';

  @override
  String get audioInstallGuideTitle => 'Installa una voce italiana offline';

  @override
  String get audioInstallGuideSteps =>
      '1. Apri le Impostazioni di Android.\n2. Vai su Sistema → Lingue → Sintesi vocale.\n3. Tocca l\'icona delle impostazioni accanto al motore vocale.\n4. Scegli Installa dati vocali → Italiano (Italia) e scarica una voce offline.\n5. Torna su Patente Italiano e tocca Ricontrolla.';

  @override
  String get audioRecheckButton => 'Ricontrolla voce';

  @override
  String get mediaPendingLabel => 'Diagramma visivo in preparazione';

  @override
  String get mediaErrorLabel => 'Immagine non disponibile';

  @override
  String get masteryNew => 'Nuovo';

  @override
  String get masteryLearning => 'In corso';

  @override
  String get masteryPractising => 'In pratica';

  @override
  String get masteryStrong => 'Solido';

  @override
  String get masteryNeedsReview => 'Da ripassare';

  @override
  String masterySemantics(String label) {
    return 'Livello di padronanza: $label';
  }

  @override
  String get feedbackCorrect => 'Corretto';

  @override
  String get feedbackCorrectWithWarning => 'Corretto — controlla i dettagli';

  @override
  String get feedbackIncorrect => 'Non esatto';

  @override
  String get feedbackSkipped => 'Risposta mostrata';

  @override
  String get confidencePrompt => 'Quanto bene lo conosci?';

  @override
  String get confidenceNeedToLearn => 'Devo impararlo bene';

  @override
  String get confidenceUnderstand => 'Lo capisco';

  @override
  String get confidenceKnowWell => 'Lo conosco bene';

  @override
  String get confidenceOverrideNotice =>
      'Programmato di nuovo per il ripasso così potrai esercitarlo in autonomia.';

  @override
  String get actionContinue => 'Continua';

  @override
  String get actionUndo => 'Annulla';

  @override
  String get examTrueLabel => 'Vero';

  @override
  String get examFalseLabel => 'Falso';

  @override
  String get offlineIndicatorLabel => 'Pronto offline';

  @override
  String get placeholderTabComingSoon =>
      'Questa sezione sarà collegata nella prossima tappa.';

  @override
  String get onboardingSkip => 'Salta configurazione';

  @override
  String onboardingStepOf(int current, int total) {
    return 'Passaggio $current di $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Impara l\'italiano per la Patente B';

  @override
  String get onboardingScopeNotice =>
      'App di studio offline indipendente — non affiliata ad autorità governative. L\'esame ufficiale della Patente B è in italiano.';

  @override
  String get onboardingLanguagePrompt => 'Scegli la lingua di supporto';

  @override
  String get onboardingLangEnglish => 'English';

  @override
  String get onboardingLangEnglishDesc => 'Spiegazioni e guida in inglese';

  @override
  String get onboardingLangNepali => 'नेपाली (Nepali)';

  @override
  String get onboardingLangNepaliDesc => 'नेपालीमा व्याख्या र सहयोग';

  @override
  String get onboardingVoiceTitle => 'Verifica voce italiana offline';

  @override
  String get onboardingVoiceDesc =>
      'La pronuncia usa la voce italiana offline del dispositivo. Puoi comunque studiare con il testo se non è installata.';

  @override
  String get onboardingVoiceReady => 'Voce italiana offline pronta';

  @override
  String get onboardingGoalTitle => 'Imposta un obiettivo quotidiano';

  @override
  String get onboardingGoalDesc =>
      'Sessioni brevi ogni giorno aiutano la memoria. Puoi riposare quando vuoi senza perdere i progressi.';

  @override
  String onboardingGoalMinutes(int minutes) {
    return '$minutes min / giorno';
  }

  @override
  String get onboardingStartLearning => 'Inizia a studiare';

  @override
  String get actionBack => 'Indietro';

  @override
  String get homeTodayTitle => 'Studio di oggi';

  @override
  String homeGoalSummary(int minutes, int scored) {
    String _temp0 = intl.Intl.pluralLogic(
      scored,
      locale: localeName,
      other: '$scored risposte oggi',
      one: '1 risposta oggi',
    );
    return 'Obiettivo: $minutes min · $_temp0';
  }

  @override
  String homeDueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count schede da ripassare',
      one: '1 scheda da ripassare',
    );
    return '$_temp0';
  }

  @override
  String get homeReviewNow => 'Ripassa ora';

  @override
  String get homeStartLesson => 'Inizia lezione';

  @override
  String get homeResumeLesson => 'Riprendi lezione';

  @override
  String get homePractiseAgain => 'Esercitati di nuovo';

  @override
  String homeLessonProgress(int done, int total) {
    return 'Passaggio $done di $total';
  }

  @override
  String get homePathHeading => 'Modulo 01 · Vocabolario della strada';

  @override
  String homePathCountHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Percorso · $count lezioni',
      one: 'Percorso · 1 lezione',
    );
    return '$_temp0';
  }

  @override
  String homeLessonNumber(int number) {
    return 'Lezione $number';
  }

  @override
  String get homeLessonLocked => 'Bloccata';

  @override
  String get homeLessonCompletedBadge => 'Completata';

  @override
  String homeLessonPrerequisiteHint(String lessonTitle) {
    return 'Completa “$lessonTitle” per sbloccare';
  }

  @override
  String homeConceptsPractised(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total parole',
      one: '1 parola',
    );
    return '$count di $_temp0 esercitate';
  }

  @override
  String homeWeeklyDaysSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni su 7 di studio questa settimana',
      one: '1 giorno su 7 di studio questa settimana',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsLanguageSection => 'Lingua e studio';

  @override
  String get settingsSupportLanguage => 'Lingua di supporto';

  @override
  String get settingsDailyGoal => 'Obiettivo quotidiano';

  @override
  String get settingsAllowNewBacklog =>
      'Includi nuove schede anche con molti ripassi';

  @override
  String get settingsAudioSection => 'Pronuncia e audio';

  @override
  String get settingsDefaultSpeed => 'Velocità audio predefinita';

  @override
  String get settingsSpeedNormal => 'Normale 1,0×';

  @override
  String get settingsSpeedSlow => 'Lento 0,75×';

  @override
  String get settingsAccessibilitySection => 'Accessibilità';

  @override
  String get settingsHighContrast => 'Tema ad alto contrasto';

  @override
  String get settingsReduceMotion => 'Riduci animazioni';

  @override
  String settingsFontScaleInfo(int percent) {
    return 'Scala testo attuale: $percent% (regolabile nelle impostazioni Android)';
  }

  @override
  String get settingsContentSection => 'Contenuti e stato offline';

  @override
  String get settingsAboutSection => 'Informazioni';

  @override
  String get settingsOfflinePromise =>
      '100% offline — nessun account, nessun cloud, nessuna pubblicità o tracciamento.';

  @override
  String get settingsDataSection => 'Dati e privacy';

  @override
  String get settingsExportButton => 'Esporta progressi';

  @override
  String get settingsExportWarning =>
      'Questa esportazione locale contiene la cronologia di studio e può includere risposte digitate.';

  @override
  String get settingsExportSuccess => 'Progressi esportati.';

  @override
  String get settingsExportError =>
      'Impossibile esportare i progressi. Riprova.';

  @override
  String get settingsImportButton => 'Importa progressi';

  @override
  String get settingsImportTitle => 'Importare i progressi?';

  @override
  String get settingsImportBody =>
      'Questo sostituisce i tuoi progressi attuali su questo dispositivo con il file di backup selezionato.';

  @override
  String get settingsImportConfirm => 'Importa progressi';

  @override
  String get settingsImportSuccess => 'Progressi importati.';

  @override
  String get settingsImportInvalidFile =>
      'Impossibile importare: questo file non è un backup valido di Patente Italiano.';

  @override
  String get settingsImportError =>
      'Impossibile importare i progressi. Prova un altro file.';

  @override
  String get settingsResetButton => 'Azzera progressi';

  @override
  String get settingsResetTitle => 'Azzerare i progressi?';

  @override
  String get settingsResetBody =>
      'Elimina definitivamente schede, cronologia dei ripassi, segnalibri e punteggi su questo dispositivo. Non può essere annullato.';

  @override
  String get settingsResetConfirm => 'Azzera progressi';

  @override
  String get settingsResetDone => 'I progressi di studio sono stati azzerati.';

  @override
  String get actionCancel => 'Annulla';

  @override
  String get lessonCheckAnswer => 'Verifica';

  @override
  String get lessonShowAnswer => 'Mostra risposta';

  @override
  String get lessonSkipListening => 'Salta ascolto';

  @override
  String get lessonRepairBadge => 'Riproviamo';

  @override
  String get lessonLeaveTitle => 'Uscire dalla sessione?';

  @override
  String get lessonLeaveBody =>
      'I tuoi progressi sono salvati sul dispositivo. Potrai riprendere più tardi.';

  @override
  String get lessonKeepStudying => 'Continua a studiare';

  @override
  String get lessonSaveAndExit => 'Salva ed esci';

  @override
  String get lessonUndoneNotice => 'Ultima risposta annullata.';

  @override
  String get lessonTypeHint => 'Scrivi in italiano';

  @override
  String get lessonArticleOptionalHint =>
      'Articolo facoltativo, ma prova a includerlo (es. la strada).';

  @override
  String get lessonOrderClear => 'Cancella';

  @override
  String get lessonReportIssue => 'Segnala problema';

  @override
  String get lessonReportSaved => 'Segnalazione salvata in locale.';

  @override
  String get lessonCompleteTitle => 'Sessione completata';

  @override
  String lessonCompleteSummary(int steps, int correct) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps passaggi completati',
      one: '1 passaggio completato',
    );
    String _temp1 = intl.Intl.pluralLogic(
      correct,
      locale: localeName,
      other: '$correct richiami autonomi',
      one: '1 richiamo autonomo',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get lessonBackToHome => 'Torna alla Home';

  @override
  String get reviewStartSession => 'Inizia sessione di ripasso';

  @override
  String get reviewAllCaughtUp => 'Tutto aggiornato per ora';

  @override
  String get reviewAllCaughtUpBody =>
      'Completa una lezione oppure fai pratica volontaria qui sotto in attesa dei prossimi ripassi.';

  @override
  String get reviewExtraPracticeTitle => 'Pratica extra volontaria';

  @override
  String get reviewExtraPracticeDesc =>
      'Esercita il vocabolario delle tue lezioni senza alterare il calendario dei ripassi.';

  @override
  String get reviewStartExtraPractice => 'Esercita il vocabolario';

  @override
  String reviewQueueBreakdown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count schede pronte dalle tue lezioni',
      one: '1 scheda pronta dalle tue lezioni',
    );
    return '$_temp0';
  }

  @override
  String get reviewReasonLearning => 'Fase di apprendimento';

  @override
  String get reviewReasonMisconception => 'Ripasso prioritario';

  @override
  String get reviewReasonScheduled => 'Ripasso programmato';

  @override
  String get reviewNeedsPracticeTitle => 'Da esercitare';

  @override
  String reviewNeedsPracticeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count schede richiedono più pratica',
      one: '1 scheda richiede più pratica',
    );
    return '$_temp0';
  }

  @override
  String get reviewNeedsPracticeDesc =>
      'Parole sbagliate due volte di recente o sbagliate con “Lo so bene”. Rispondi correttamente due volte di fila per superarle.';

  @override
  String get reviewStartNeedsPractice => 'Esercita le schede difficili';

  @override
  String reviewBookmarkedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parole salvate',
      one: '1 parola salvata',
    );
    return '$_temp0';
  }

  @override
  String get dictSearchHint => 'Cerca in italiano, inglese o nepalese...';

  @override
  String get dictFilterAll => 'Tutti';

  @override
  String get dictFilterNeedsReview => 'Da ripassare';

  @override
  String get dictFilterSaved => 'Salvati';

  @override
  String get dictEmptyResult => 'Nessuna parola trovata.';

  @override
  String get dictClearFilters => 'Azzera filtri';

  @override
  String get dictBookmarkSemantics => 'Salva parola';

  @override
  String get dictUnbookmarkSemantics => 'Rimuovi parola salvata';

  @override
  String dictPluralLabel(String plural) {
    return 'Plurale: $plural';
  }

  @override
  String get dictRelatedHeading => 'Termini correlati o confondibili';

  @override
  String get dictPractiseWord => 'Esercita questa parola';

  @override
  String get progressDueNow => 'Da ripassare ora';

  @override
  String get progressActiveWeek => 'Attivo questa settimana';

  @override
  String get progressDelayedRecall => 'Richiamo differito (≥24h)';

  @override
  String get progressNotEnoughData =>
      'Ripassa in un altro giorno per vedere il richiamo differito';

  @override
  String get progressMasteryHeading => 'Padronanza delle parole';

  @override
  String get progressErrorsHeading => 'Errori ricorrenti';

  @override
  String get progressNoErrorsYet => 'Nessun errore ricorrente registrato.';

  @override
  String get progressReadinessHeading => 'Stima di preparazione all\'esame';

  @override
  String get progressReadinessDisclaimer =>
      'Stima euristica basata sulle simulazioni a tempo recenti (≤3 errori), non una garanzia di superamento dell\'esame ufficiale.';

  @override
  String get examDraftPracticeBanner =>
      'Anteprima pratica in bozza — il pacchetto base non include ancora il listato ufficiale da 30 domande Patente B.';

  @override
  String get examRulesSummary =>
      'Regole ufficiali Patente B: 30 domande Vero/Falso · 20 minuti (senza pausa) · idoneo con ≤3 errori · solo italiano durante la prova.';

  @override
  String get examStartPreview => 'Avvia anteprima pratica';

  @override
  String examQuestionOf(int current, int total) {
    return 'Domanda $current di $total';
  }

  @override
  String get examOverviewButton => 'Elenco';

  @override
  String get examFlagQuestion => 'Segna';

  @override
  String get examPrevious => 'Precedente';

  @override
  String get examNext => 'Successiva';

  @override
  String get examFinish => 'Consegna';

  @override
  String get examFinishDialogTitle => 'Consegnare la prova pratica?';

  @override
  String examFinishDialogBody(int answered, int total, int unanswered) {
    String _temp0 = intl.Intl.pluralLogic(
      unanswered,
      locale: localeName,
      other: '$unanswered (contano come errori)',
      one: '1 (conta come errore)',
    );
    return 'Risposte: $answered di $total · Senza risposta: $_temp0.';
  }

  @override
  String examErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errori',
      one: '1 errore',
    );
    return '$_temp0';
  }

  @override
  String progressMocksCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count di 5 simulazioni complete svolte',
      one: '1 di 5 simulazioni complete svolte',
    );
    return '$_temp0';
  }

  @override
  String get examSubmitConfirm => 'Consegna prova';

  @override
  String get examPassed => 'Idoneo';

  @override
  String get examNotPassed => 'Non idoneo';

  @override
  String get examReviewHeading => 'Revisione dopo la consegna';

  @override
  String get examShowStudyExplanation => 'Nota di studio non ufficiale';

  @override
  String get examSimulationTitle => 'Simulazione esame ufficiale';

  @override
  String get examSimulationStart => 'Avvia esame da 30 domande';

  @override
  String examSignsGroupHeading(int count) {
    return 'Segnaletica e semafori · $count capitoli';
  }

  @override
  String examRulesGroupHeading(int count) {
    return 'Norme, veicoli e sicurezza · $count capitoli';
  }

  @override
  String examChapterMeta(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count domande',
      one: '1 domanda',
    );
    return '$_temp0 · $percent% corrette';
  }

  @override
  String get examTapToZoom => 'Tocca l\'immagine per ingrandire';

  @override
  String get examWordHelpTitle => 'Aiuto parole (tocca una parola)';

  @override
  String examCorrectAnswerLabel(String answer) {
    return 'Risposta corretta: $answer';
  }

  @override
  String get examNextQuestion => 'Prossima domanda';

  @override
  String get examBackToChapters => 'Torna ai capitoli';

  @override
  String examMistakesHeading(int count) {
    return 'Errori ($count)';
  }

  @override
  String get examNoMistakes => 'Zero errori — ottimo lavoro!';

  @override
  String get examHistoryHeading => 'Simulazioni recenti';

  @override
  String homeChapterLabel(int number) {
    return 'Capitolo $number';
  }

  @override
  String homeChapterProgress(int done, int total) {
    return '$done/$total completate';
  }

  @override
  String get signsScreenTitle => 'Segnali stradali';

  @override
  String get signsOpenFromDictionary => 'Segnali stradali italiani';

  @override
  String get signsOpenFromDictionarySubtitle =>
      'Esplora i veri segnali stradali per categoria';

  @override
  String get signsOpenFromExam => 'Esplora i veri segnali stradali';

  @override
  String get signsEmptyTitle => 'Nessun segnale approvato al momento';

  @override
  String get signsEmptyBody =>
      'I segnali stradali reali da Wikimedia Commons appariranno qui una volta approvati.';

  @override
  String signsQuizCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count domande d\'esame',
      one: '1 domanda d\'esame',
    );
    return '$_temp0';
  }

  @override
  String signsPractiseQuestions(int count) {
    return 'Esercitati con questo segnale ($count)';
  }

  @override
  String get signsNoLinkedQuestions =>
      'Nessuna domanda ufficiale corrisponde ancora al nome di questo segnale.';

  @override
  String get signsAddToReview => 'Aggiungi al ripasso';

  @override
  String get signsAddedToReview => 'Aggiunto alla coda di ripasso.';

  @override
  String get signsAlreadyInReview => 'Nella coda di ripasso';

  @override
  String get signsAttributionHeading => 'Immagini dei segnali stradali';

  @override
  String signsAttributionButton(int count) {
    return 'Immagini dei segnali stradali ($count)';
  }

  @override
  String get signsAttributionEmpty =>
      'Nessuna immagine di segnali da Wikimedia Commons è ancora inclusa.';

  @override
  String get signsLicenseLabel => 'Licenza';

  @override
  String get signsAuthorLabel => 'Autore';

  @override
  String get signsSourceLabel => 'Fonte';

  @override
  String get signsOfficialRefLabel => 'Riferimento normativo (DPR 495/1992)';

  @override
  String get signsReviewPrompt => 'Che cosa indica questo segnale stradale?';

  @override
  String get examEndAction => 'Termina esame';

  @override
  String get examEndDialogTitle => 'Terminare l\'esame?';

  @override
  String examEndDialogBody(int answered, int total, int unanswered) {
    String _temp0 = intl.Intl.pluralLogic(
      unanswered,
      locale: localeName,
      other: '$unanswered (contano come errori)',
      one: '1 (conta come errore)',
      zero: '0',
    );
    return 'Le risposte date finora verranno valutate. Risposte: $answered di $total · Senza risposta: $_temp0.';
  }

  @override
  String get examContinueAction => 'Continua esame';

  @override
  String get examEndAndSeeResult => 'Termina e vedi risultato';

  @override
  String examResultCorrectCount(int correct, int total) {
    return 'Corrette: $correct/$total';
  }

  @override
  String examResultWrongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errate',
      one: '1 errata',
      zero: '0 errate',
    );
    return '$_temp0';
  }

  @override
  String examResultUnansweredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count senza risposta (contano come errori)',
      one: '1 senza risposta (conta come errore)',
      zero: '0 senza risposta',
    );
    return '$_temp0';
  }

  @override
  String examYourAnswerLabel(String answer) {
    return 'Tua risposta: $answer';
  }

  @override
  String get examUnansweredLabel => 'Senza risposta';

  @override
  String get examHistoryCardTitle => 'Storico';

  @override
  String get examTrendChartTitle => 'Andamento punteggi (% corrette)';

  @override
  String get examTrendPassLineLabel => 'Soglia 90%';

  @override
  String examTrendFirstVsLast(
    int window,
    int firstAvg,
    int lastAvg,
    String delta,
  ) {
    return 'Media prime $window: $firstAvg% · Media ultime $window: $lastAvg% ($delta)';
  }

  @override
  String get examHistoryTapToReview => 'Tocca per rivedere gli errori';

  @override
  String get examHistoryReviewTitle => 'Revisione simulazione';

  @override
  String examHistoryDurationLabel(String duration) {
    return 'Durata: $duration';
  }

  @override
  String examChapterSessionsTrend(int count, String trend) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessioni',
      one: '1 sessione',
    );
    return '$_temp0: $trend';
  }

  @override
  String get examWhyHeading => 'Perché?';

  @override
  String get examAboutThisSign => 'Scopri questo segnale';

  @override
  String get audioListenAgainLabel => 'Ascolta di nuovo';

  @override
  String get settingsAutoPlayWords => 'Riproduci automaticamente le parole';

  @override
  String get dictPracticeButton => 'Esercitati';

  @override
  String get dictVocabQuizButton => 'Quiz vocaboli';

  @override
  String get dictFilterWithPictures => 'Con immagini';

  @override
  String get dictPracticeTitle => 'Pratica dizionario';

  @override
  String get dictPracticeReveal => 'Mostra significato';

  @override
  String get dictPracticeDidNotKnow => 'Non lo sapevo';

  @override
  String dictPracticeCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parole',
      one: '1 parola',
    );
    return 'Ripassate $_temp0';
  }

  @override
  String get dictPracticeEmptyFilter => 'Nessuna parola per questo filtro.';

  @override
  String get dictPracticeAgain => 'Esercitati di nuovo';

  @override
  String get vocabQuizTitle => 'Quiz vocaboli';

  @override
  String get vocabQuizPickMeaning => 'Scegli il significato';

  @override
  String get vocabQuizPickWordAudio => 'Ascolta e scegli la parola italiana';

  @override
  String get vocabQuizPickPicture => 'Scegli l\'immagine corretta';

  @override
  String vocabQuizScoreSummary(int correct, int total, int percent) {
    return 'Punteggio: $correct/$total ($percent%)';
  }

  @override
  String get vocabQuizSavedToHistory => 'Salvato nello storico dei quiz.';

  @override
  String get vocabQuizPlayAgain => 'Nuovo quiz da 20 domande';

  @override
  String get signLessonPickNamePrompt => 'Scegli il nome di questo segnale';

  @override
  String get signLessonPickSignPrompt => 'Scegli il segnale corrispondente';

  @override
  String get signLessonListenPickPrompt => 'Ascolta e scegli il segnale';

  @override
  String get signLessonOfficialTfPrompt => 'Verifica d\'esame (Vero / Falso)';

  @override
  String signLessonSignsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segnali',
      one: '1 segnale',
    );
    return '$_temp0';
  }

  @override
  String get practiceHubTitle => 'Esercita le parole';

  @override
  String get practiceHubDesc =>
      'Scegli una lista e un tipo di parola. Le parole arrivano in ordine casuale con il significato.';

  @override
  String get practiceSourceNeedsReview => 'Da ripassare';

  @override
  String get practiceSourceMistakes => 'Errori';

  @override
  String get practiceSourceConfusing => 'Parole che confondi';

  @override
  String get practiceSourceLookedUp => 'Cercate nelle domande';

  @override
  String get practiceSourceSaved => 'Parole salvate';

  @override
  String get practiceSourceAll => 'Tutte le parole (casuale)';

  @override
  String get wordTypeAll => 'Tutte';

  @override
  String get wordTypeNouns => 'Nomi';

  @override
  String get wordTypeVerbs => 'Verbi';

  @override
  String get wordTypeAdjectives => 'Aggettivi';

  @override
  String get wordTypeOther => 'Altro';

  @override
  String get wordPracticeKnown => 'La sapevo';

  @override
  String get wordPracticeMissed => 'Sto imparando';

  @override
  String get wordPracticeEmpty => 'Nessuna parola in questa lista.';

  @override
  String wordPracticeDone(int count) {
    return 'Hai esercitato $count parole';
  }

  @override
  String get wordPracticeMore => 'Continua';

  @override
  String get wordPracticeFinish => 'Fine';

  @override
  String wordPracticeProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String dictWordCount(int count) {
    return '$count parole';
  }

  @override
  String get dictFilterMistakes => 'Errori';

  @override
  String get dictFilterConfusing => 'Difficili';

  @override
  String get dictFilterLookedUp => 'Cercate';

  @override
  String get dictClearAllFilters => 'Azzera filtri';

  @override
  String wordsCountShort(int count) {
    return '$count';
  }

  @override
  String get practiceSourcePhrases => 'Frasi comuni';
}
