# Strategia di collaudo

Usare Swift Testing per il dominio, XCTest per integrazione e prestazioni, XCUITest per flussi supportati e collaudo manuale per sensori, background e collegamenti. Solo fixture sintetiche riproducibili, con seme, orologio, calendario, fuso e unità espliciti. Niente esportazioni personali nel repository.

| Prova | Stimolo | Esito da verificare |
|---|---|---|
| M1 archivio | Inserimenti concorrenti, riapertura, migrazione da ogni schema, errore di scrittura | Relazioni, conteggi e precisione conservati, errore visibile, originale recuperabile |
| M2 percorso completo | Creare 10 minuti su iPhone, attendere ricevuta, spegnere telefono e rete, correre con Watch e riavviare app dopo salvataggio | Durata e distanza reali disponibili localmente, un solo risultato dopo riconnessione, verifica ID e valori |
| M2 protocollo | Duplicare, invertire e perdere ultimo blocco e conferma finale anche con scrittura Salute pendente, simulare crash prima e dopo commit, inviare versione ignota | Nessun doppione o eliminazione prematura, ripresa con lo stesso ID, errore gestibile |
| M3 motore | Campioni sintetici irregolari, pausa al limite fase, doppio salto, estensione, GPS assente, ritmo instabile | Nessun doppio passaggio, tempi attivi corretti, dati mancanti espliciti, avvisi limitati |
| M3 hardware | Crash, nuova sessione concorrente, memoria esaurita, riavvio, permessi revocati, schermo bloccato, telefono solo | Recupero o parziale segnalato, perdita quantificata, niente duplicati in Salute |
| M4 voce | AirPods su iPhone con Watch primario e poi su Watch isolato. Musica, podcast, telefonata, blocco, polso abbassato, disconnessione | Annotare uscita, ritardo, interruzione e ripresa, nessun replay o doppio comando. Controllare continuità FC |
| M5 UI | Testo grande, VoiceOver, temi, schermo piccolo, mese e settimana, cambio fuso e ora legale | Azioni raggiungibili, giorno corretto, storico intatto |
| M6 import | File corrotti, archivi sovradimensionati, record ripetuti o simili, annullamento, ripresa, backup troncato | Nessun blocco UI, conflitti espliciti, ripristino valido equivalente e originale salvo se fallisce |
| M7 piano | Stesso input ripetuto, storico scarso, salti, scarico, tapering, rifiuto e proposta obsoleta, XML ostile | Stesso piano logico, limiti esposti, nessuna modifica silenziosa, input non valido respinto |
| M8 analisi | Percorso sintetico lungo, pause, split incompleto, rete assente | Totali da dati originali, grafico ridotto, percorso disponibile senza cartografia |
| M9 regressione | Ripetere tutti i casi sulle versioni supportate e con build Release | Allegare risultati aggregati e limiti, riesaminare privacy e consumi |

## Registro delle prove

Per ogni esecuzione registrare commit, build, piattaforma, dispositivo generico, versioni, fixture, procedura, esito atteso e osservato, misure e anomalie. Mai conservare identificativi hardware, percorsi reali o valori sanitari personali. Distinguere superato, fallito, bloccato e non eseguito. I test su simulatore non sostituiscono la prova con dispositivi abbinati.

M0 comprende inventario locale, revisione indipendente di architettura e dati, controllo dei collegamenti e verifica di buona formazione dei due esempi con xmllint --nonet --noout. Nessun test applicativo eseguito.

## M1 · 28 dicembre 2026

Xcode 27.3. Superati tutti gli 8 test su ciascuno dei tre ambienti, macOS arm64, iPhone 16 simulato iOS 27.3 e Apple Watch SE 3 40 mm simulato watchOS 27.3. Due test del dominio e sei di persistenza. Inclusi passo con valori non validi, migrazione e riapertura, limiti calendario, sostituzione per UUID, lotti invalidi, replay, conflitti tra scritture concorrenti sullo stesso attore e conservazione di un file che impedisce l’apertura.

Build Release generica per iOS con Watch incorporato e firma disabilitata, build Debug per i due simulatori. Verificati visivamente avvio e riavvio di entrambe le app con messaggio «Archivio locale pronto». I due simulatori risultano abbinati e connessi. Questa verifica non è un test XCUITest. Prove di trasferimento ancora da eseguire. Per il dispositivo fisico vedere il resoconto successivo.

Dalla radice per le build e i test su Mac, poi dalla cartella del package per i simulatori con i nomi indicati. Lo schema aggregato del package esegue entrambe le suite.

```sh
swift test --package-path Packages/Run74Kit
xcodebuild -project Run74.xcodeproj -scheme Run74 -configuration Release -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
xcodebuild -project Run74.xcodeproj -scheme Run74Watch -destination 'generic/platform=watchOS Simulator' CODE_SIGNING_ALLOWED=NO build
xcodebuild -project Run74.xcodeproj -scheme Run74 -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
cd Packages/Run74Kit
xcodebuild test -scheme Run74Kit-Package -destination 'platform=iOS Simulator,name=iPhone 16' -parallel-testing-enabled NO
xcodebuild test -scheme Run74Kit-Package -destination 'platform=watchOS Simulator,name=Apple Watch SE 3 (40mm)' -parallel-testing-enabled NO
```

### Prima installazione fisica M1

iPhone 16 con iOS 27.2.1 e modalità sviluppatore attiva. Il profilo generato per la destinazione generica non includeva il telefono (0xe8008012). La build Debug destinata al telefono con registrazione e aggiornamento automatico del provisioning ha risolto l’errore. Firma verificata con codesign e installazione di Run74 0.1.0 (1) confermata da devicectl. Dopo un primo avvio negato da iOS, il proprietario ha confermato che Run74 si apre sul telefono. Installazione e prove sul Watch fisico sospese su richiesta del proprietario. Team fornito localmente a entrambi i target senza registrarlo in Git.

## M2 · 28 dicembre 2026

Xcode 27.3. Superati 13 test del package su ciascuno dei tre ambienti, Mac arm64, iPhone 16 simulato e Apple Watch SE 3 simulato. Cinque nuovi test coprono due archivi indipendenti, conferme accorpate, duplicati, riapertura, messaggi fuori ordine o non validi, sostituzione del Watch, risultato parziale, migrazione e indipendenza fra ricevuta iPhone e conferma Salute. Build Release senza firma riuscita anche dal contenuto dell’indice Git privo di team. Controllate nel bundle Watch le descrizioni dei permessi e la modalità workout-processing.

XCUITest superato su iPhone 16 simulato. Ogni esecuzione Debug usa un archivio temporaneo distinto e disabilita il trasporto per non inviare la seduta di prova. Il test preme «Salva e invia al Watch», controlla la seduta da 10 minuti, termina e riapre l’app, verifica che sia ancora programmata. Richiede un simulatore iOS 27 disponibile, ad esempio quello denominato Run74 QA.

```sh
xcodebuild test -project Run74.xcodeproj -scheme Run74 -destination 'platform=iOS Simulator,name=Run74 QA' -parallel-testing-enabled NO
```

Prova separata con WatchConnectivity attivo su coppia simulata. Creazione persistente sul telefono riuscita. La seduta non è comparsa sul Watch e il telefono non ha mostrato «Pronto sul Watch». Dettagli in KNOWN_ISSUES.md. Nessun test HealthKit con sensori reali né avvio sul Watch fisico in questa prova. Alla ripresa del collaudo eseguire il percorso M2 della matrice, verificare conferma prima di disconnettere, autorizzazioni negate, risultato unico alla riconnessione, apertura senza debugger e coerenza con Salute.

### Aggiornamento fisico M2 · 28 dicembre 2026

iPhone 16 con iOS 27.2.1, aggiornamento in loco da M1, sorgenti 376a906. Firma verificata e profilo compatibile con il telefono. Per distinguere l’installazione, build Debug con override locali MARKETING_VERSION=0.2.0 e CURRENT_PROJECT_VERSION=2. devicectl ha confermato versione installata, avvio e presenza del processo. Nessuna verifica visiva della schermata fisica, nessuna prova sul Watch o con i sensori.
