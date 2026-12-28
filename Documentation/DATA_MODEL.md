# Modello dati di riferimento

Archivio SwiftData privato per dispositivo, senza CloudKit. UUID applicativi stabili creati all’origine, indipendenti dagli identificatori locali di SwiftData. Istanti assoluti UTC, giorno civile e fuso della pianificazione conservati separatamente. Settimana ISO da lunedì, intervalli chiusi a sinistra e aperti a destra. Metri, secondi, secondi/km, battiti/minuto e passi/minuto. Valore assente distinto da zero.

| Entità | Dati e relazioni | Accesso o vincolo |
|---|---|---|
| AthleteProfile | Profilo locale, giorni disponibili, lungo e preferenze per giorno | Un profilo attivo |
| RaceGoal | Profilo, data, distanza, modalità, tempo facoltativo | Profilo e data |
| TrainingPlan | Gara, periodo, riferimento alla revisione approvata | ID piano |
| TrainingPlanRevision | Piano, numero, revisione base, motivo, regole, input sintetici, decisione e istante | Unica per piano e numero, contenuto immutabile |
| ScheduledWorkout | ID logico, revisione, giorno, fuso, prescrizione congelata, stato programmato o saltato | Revisione e giorno, unica per revisione e ID logico |
| WorkoutTemplate | Nome, versione, tipo, sequenza ordinata di passi e blocchi | ID e versione |
| WorkoutStep | ID locale, ruolo, fine manuale o durata o distanza positiva, intervalli opzionali di passo e FC | Valore ordinato, estremi coerenti |
| RepeatBlock | ID locale, conteggio positivo e passi ordinati | Un livello iniziale, limite di espansione |
| RecordedActivity | Registratore, ID seduta e revisione facoltativi, prescrizione eseguita, inizio, tempo attivo e totale, distanza, aggregati, stato parziale o completo | UUID unico, inizio e chiave stabile per ordinamento |
| ActivitySample | Istante, grandezza, valore, unità, qualità e origine | Flusso biometrico o cinematico |
| GPSPoint | Istante, latitudine, longitudine, quota e accuratezze disponibili | Flusso geografico |
| WorkoutIntervalResult | Attività, ordine, passo prescritto, ripetizione, estremi, aggregati, motivo di fine | Attività e ordine |
| WeeklyTrainingSummary | Settimana, fuso, revisione, km e tempi previsti ed eseguiti, conteggi | Cache rigenerabile per settimana e revisione |
| TrainingFeedback | Attività, sforzo percepito facoltativo, scala, note e data | Attività |
| ImportRecord | Fonte, ID esterno, versione, impronta, origine del file, stato, attività collegata | Unicità fonte e ID esterno con ambito di origine |
| SyncRecord | Evento, oggetto, versione, direzione, stato, tentativi e ricevuta | ID evento e direzione, indice stato e prossimo tentativo |
| UserPreferences | Unità, avvisi indipendenti, soglie, periodicità, destinazione voce | Profilo e dispositivo |

I passi e i blocchi sono valori versionati nella prescrizione. Le revisioni conservano la storia tramite istantanee delle sedute. L’approvazione sposta il puntatore attivo in transazione. Una modifica del modello non altera le sedute congelate. Più tentativi possono riferirsi alla stessa seduta. Il completamento deriva dal collegamento confermato, senza duplicare i chilometri. Lo storico sopravvive alla rimozione di un piano.

## Flussi e recupero

ActivitySample e GPSPoint sono record logici in blocchi binari immutabili con versione, tipo, attività, sequenza, inizio, fine, conteggio e controllo di integrità. Unicità su attività, tipo e sequenza. Conservare precisione, tempi e valori originali ricevuti. Non materializzare un oggetto SwiftData per punto. Provare inizialmente lotti fino a 5 secondi o 64 KiB, anticipando il salvataggio a ogni cambio fase. Misurare perdita effettiva, costo energetico e memoria prima di fissare la dimensione.

Checkpoint con ID attività, prescrizione, fase, ripetizione, estensioni, pause, contatori e ultima sequenza persistita. Aggiornamento atomico insieme ai blocchi. Distinguere il completamento locale dagli stati di scrittura HealthKit e invio. Sul Watch solo preferenze necessarie, prossime sedute, sessione corrente e risultati non confermati. Su iPhone liste a cursore con pagine iniziali da 50, calendario per intervallo, dettaglio a finestre e riduzione solo per grafici. Invalidare le settimane coinvolte anche per spostamenti, unioni e cancellazioni.

## Importazione e identità

1. Elaborare un file alla volta, a lotti con cursore durevole e annullamento cooperativo. Dove il parser non consente ripresa sicura, rileggere il singolo file deduplicando i lotti già salvati. Limitare dimensioni, espansione degli archivi e percorsi consentiti. Provare export Strava estratto e poi archivio compresso, inclusi file associati. Verificare fattibilità nativa di ZIP, gzip e FIT prima di prometterne la copertura.
2. Riconoscere prima UUID Run74 e alias HealthKit. Per scritture proprie usare [identificatore di sincronizzazione](https://developer.apple.com/documentation/healthkit/hkmetadatakeysyncidentifier) distinto per oggetto e versione crescente. Mantenere più ImportRecord per attività. Una nuova versione della stessa fonte richiede riconciliazione, mai sovrascrittura implicita da vincolo unico.
3. In assenza di ID esterno usare impronta canonica della fonte e del record. Fra fonti diverse proporre candidati per orario, durata e distanza. Chiedere conferma prima di unire, conservare provenienza e possibilità di separazione. Tenere i candidati sospesi fuori dai totali duplicati, mostrando il motivo. Una rimozione esplicita in Salute ritira il collegamento e richiede una politica distinta per le copie locali.

## Integrità e portabilità

[Schema versionato e migrazioni](https://developer.apple.com/documentation/swiftdata/schemamigrationplan) fin dal primo rilascio. Migrazione semplice se compatibile, personalizzata e verificata per trasformazioni. Conservare copia recuperabile prima delle modifiche, validare conteggi, relazioni e campioni. In caso di errore preservare l’originale e segnalare, mai azzerare automaticamente.

Backup logico completo fuori allenamento a scritture sospese, con manifest, versioni, conteggi e checksum per blocco. Segnalare quanto è ancora solo sul Watch. Ripristino in archivio separato, validazione, migrazione e scambio recuperabile. Riconciliare code e ancore locali prima di riattivare invii evitando riscritture in Salute. Niente copia del solo file SQLite attivo. Proteggere archivio e temporanei nel contenitore dell’app, verificare scrittura a schermo bloccato e dopo riavvio. Proposta per la privacy da verificare su entrambi i dispositivi prima di usare dati reali. Escludere dai backup automatici archivio con file ausiliari, campioni, code e temporanei in directory controllate dall’app. Controllare [attributi di esclusione](https://developer.apple.com/documentation/foundation/urlresourcevalues/isexcludedfrombackup) dopo ricreazione o migrazione e verificare con un ripristino di prova. Senza un backup esplicito, perdere il dispositivo può quindi comportare perdita dei dati locali. File esportati sensibili, destinazione esplicita, eliminazione dei temporanei e scelta della protezione del backup prima di M6.

## Sottoinsieme verificabile in M1

RunSchemaV1 contiene la sola seduta datata con durata. RunSchemaV2 aggiunge attività e blocco sintetico con migrazione leggera. Il collegamento alla prescrizione è un UUID facoltativo per permettere una registrazione autonoma. Salvataggi locali a parità di UUID sostituiscono il riepilogo. I lotti contengono da 1 a 500 elementi con ID distinti. La query per intervallo ha limite obbligatorio da 1 a 500 e ordinamento per data e UUID.

Un solo flusso di prova per attività. Blocco da 1 a 65.536 byte, chiave attività e sequenza. La replica identica è accettata, quella incompatibile è respinta. Il payload opaco serve a misurare la persistenza. Codec dei sensori, manifest, protezione a dispositivo bloccato e checkpoint di corsa restano da realizzare. Nessuna migrazione automatica con cancellazione del database in caso di errore.

## M2 · Versioni 3 e 4

V3 aggiunge lo stato Exchange con ruolo, generazione, seduta corrente, ultimo risultato e conferme. Activity distingue le registrazioni parziali. V4 aggiunge HealthWrite per gli UUID in attesa di conferma da Salute. La registrazione locale e i marcatori pendenti vengono salvati insieme. Una ricevuta dell’iPhone non elimina HealthWrite. Il Watch conserva l’ultimo risultato e non elimina i precedenti ancora da riconciliare con Salute. Il telefono conserva lo storico. Nella versione iniziale zero metri è visualizzato come distanza non rilevata e non produce un passo. Non è ancora possibile distinguere una distanza realmente nulla da un dato assente.

Il messaggio JSON v1 contiene generazione, seduta oppure risultato e ricevuta. Chiavi ordinate, limite di 4096 byte, controlli su ruolo, ID, valori e versione. Le repliche identiche sono innocue. Un Watch vergine può accettare una prescrizione completa anche dopo la prima generazione. Questo non ricostruisce risultati persi prima della consegna.
