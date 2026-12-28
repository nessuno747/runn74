# Architettura approvata

Un progetto Xcode con due app SwiftUI e un package Swift locale. Il telefono conserva lo storico e decide il piano. Ogni corsa ha un solo registratore. Nessun processo remoto. Nessuna sincronizzazione dell’intero archivio.

## Struttura prevista a partire da M1

    Run74.xcodeproj
    Apps/Shared/
    Apps/iOS/
    Apps/watchOS/
    Packages/Run74Kit/Sources/
        RunningCore/
        DataStore/
        WorkoutEngine/
        TrainingEngine/
        ImportExport/
    Packages/Run74Kit/Tests/
    Tests/{Integration,UI,Performance,Fixtures}/
    Documentation/

Creare i moduli solo alla prima necessità. RunningCore contiene contratti di valore, unità e identificatori. DataStore dipende dal nucleo e gestisce archivi e transazioni. WorkoutEngine e TrainingEngine sono indipendenti tra loro e dal database. ImportExport produce record validati a lotti. Le app compongono i servizi. Gli adattatori HealthIntegration, SyncEngine e AudioFeedback vivono in cartelle condivise del package con codice specifico per piattaforma dove serve. Solo iPhone collega pianificazione completa, analisi storica e importatori. Nessuna dipendenza inversa dalle viste.

## Contratti e responsabilità

- L’interfaccia sul MainActor riceve riepiloghi immutabili e invia intenzioni. Nessun oggetto persistente mutabile attraversa gli attori. Letture limitate e scritture isolate in [ModelActor](https://developer.apple.com/documentation/swiftdata/modelactor), creato fuori dal percorso UI. Controllare l’esecutore con Instruments. OSLog per tempi, conteggi ed errori privi di coordinate o valori sanitari.
- Il motore di corsa riceve prescrizione congelata, comandi, tempo monotono e campioni ordinati. Produce stato, eventi di fase e risultati. Stati previsti pronto → attivo ↔ pausa → finalizzazione → salvato, con recupero o risultato parziale esplicito in caso di guasto. Serializzare le transizioni, ignorare doppi comandi, escludere le pause, conservare timestamp assoluti per ripartenze. Usare distanze cumulative di una sola sorgente per tratto. Mai sommare distanza HealthKit e GPS. Aggiornare la UI alla frequenza utile senza ridurre l’acquisizione.
- Il motore di pianificazione riceve profilo, gara, riepiloghi, riscontri e calendario esplicito. Restituisce una proposta con versione delle regole, basi di calcolo, motivi e incertezza. A parità di input produce lo stesso risultato. Scartare proposte basate su revisioni superate. Con storico insufficiente dichiarare il limite. Prima di M7 documentare fonti, ipotesi e validazione delle regole sportive. Nessuna prescrizione medica o AI in esecuzione.

## Percorso critico di una corsa

1. iPhone salva seduta e versione. [WatchConnectivity](https://developer.apple.com/documentation/watchconnectivity/wcsession) trasferisce un insieme sostituibile di prossime sedute tramite application context, con versione crescente ed eliminazioni implicite nel perimetro dichiarato. Watch verifica, salva e conferma. Mostrare «Pronto sul Watch» solo per la versione confermata. Offline resta eseguibile l’ultima copia locale con versione visibile.
2. Watch congela la seduta e genera l’ID attività. È l’unica sede dei comandi e del salvataggio in Salute per questa corsa. In modalità autonoma iPhone ricopre lo stesso ruolo. Su partenza concorrente offline segnalare la possibile sovrapposizione alla riconnessione.
3. [HealthKit](https://developer.apple.com/documentation/healthkit/running-workout-sessions) gestisce la sessione. In M2 provare subito una sessione reale con durata e distanza, poi estendere in M3. Su Watch abilitare Workout processing e Audio per suono o aptica. Un secondo workout può interrompere il primo. Limitare CPU in background. Per la [traccia](https://developer.apple.com/documentation/healthkit/creating-a-workout-route) ottenere permessi Core Location e HealthKit separati, inserire punti a lotti e finalizzare dopo il workout. Se manca GPS, esplicitare la lacuna.
4. Salvare checkpoint a ogni transizione e con i lotti. Dopo crash tentare [recupero della sessione attiva](https://developer.apple.com/documentation/healthkit/hkhealthstore/recoveractiveworkoutsession(completion:)), ricollegare delegati, builder e sorgente, riconciliare il checkpoint. Se impossibile, offrire il parziale. Se prima della partenza manca il permesso di scrittura necessario, lasciare accessibili piani e storico, indicare il permesso mancante e non avviare una sessione dipendente da esso. Se manca solo una metrica opzionale, ometterla. Se la finalizzazione in Salute fallisce, conservare il risultato locale con stato pendente, riprovare solo con autorizzazione valida e riconciliare l’ID prima di riscrivere.
5. Concludere localmente e accodare il riepilogo nella medesima transazione. Confermare separatamente ricezione del riepilogo e completezza dei flussi. Mostrare le metriche già disponibili se la traccia è ancora in transito.

## Protocollo differito

Dopo attivazione usare [transferUserInfo](https://developer.apple.com/documentation/watchconnectivity/wcsession/transferuserinfo(_:)) per esiti e ricevute, transferFile per blocchi voluminosi. Busta con protocolVersion, eventID, entityID, revision, kind e payload. Per i file includere flusso, sequenza, conteggio e checksum. Conservare il file ricevuto in posizione propria prima del ritorno dal callback. Persistenza locale della coda, riconciliazione all’attivazione e ai cambi di connettività, tentativi distanziati e limitati senza polling. Nessun requisito di raggiungibilità immediata.

Il destinatario convalida versione, limiti e impronta, salva dati e ricevuta insieme, poi invia conferma applicativa. Un duplicato valido riceve di nuovo la conferma. Stesso ID con contenuto diverso genera conflitto. Ignorare revisioni obsolete, conservare quelle incompatibili in attesa di aggiornamento e segnalarle. Nessuna conferma ricorsiva. Un manifest finale per attività indica per ogni flusso anche vuoto le sequenze attese, il conteggio e le impronte. L’iPhone conferma il completamento solo dopo verifica e salvataggio del riepilogo e di tutti i blocchi. La ricevuta finale identifica attività, revisione e impronta del manifest. Sul Watch eliminare la copia solo dopo tale ricevuta e dopo aver risolto eventuali scritture pendenti in Salute sul registratore. In carenza di spazio segnalare il rischio prima della partenza. Mai sovrascrivere risultati in attesa.

## Salute e voce

Richiedere [permessi](https://developer.apple.com/documentation/healthkit/authorizing-access-to-health-data) minimi per tipo e funzione, descrizioni di lettura e scrittura localizzate e capability per entrambi i target. L’esito della richiesta non prova il consenso alla lettura. Su iPhone combinare osservatore, [consegna in background](https://developer.apple.com/documentation/healthkit/hkhealthstore/enablebackgrounddelivery(for:frequency:withcompletion:)) con relativo entitlement e query ancorate a pagine anche alla riapertura. Salvare ancora e modifiche insieme. Non riesportare importazioni automaticamente. Gestire revoche e cancellazioni esplicite separatamente dai risultati vuoti.

Il [mirroring HealthKit](https://developer.apple.com/videos/play/wwdc2023/10023/) serve solo agli eventi in diretta. Registrare il gestore al lancio. Usare ID, sequenza e scadenza per gli avvisi, mai riprodurre arretrati. Una sola uscita vocale selezionata per volta. Sintesi locale sull’iPhone con AirPods collegate al telefono oppure sul Watch con uscita propria. Nessun cambio forzato di dispositivo. Valutare [attenuazione musica e interruzione del parlato](https://developer.apple.com/documentation/avfaudio/avaudiosession/categoryoptions-swift.struct/interruptspokenaudioandmixwithothers) soltanto durante l’avviso, poi rilasciare la sessione notificando le altre app. Filtrare il passo con finestra temporale, permanenza fuori fascia, soglia di rientro e intervallo minimo tra avvisi. Limiti in [Problemi aperti](KNOWN_ISSUES.md).

## Stato M1

I due target condividono la stessa schermata SwiftUI fino alla divergenza dei flussi. Una sola istanza di RunStore per archivio, conservata a livello App. Tutte le scritture passano per quel ModelActor. L’isolamento non si estende a due contenitori indipendenti aperti sullo stesso percorso. Apertura con @concurrent fuori dal MainActor, tentativo esplicito dopo errore, OSLog limitato a esito e tipo di errore. Nessuna autorizzazione sanitaria o di posizione richiesta in questa fase.

Riferimenti Apple per [ciclo di vita SwiftUI](https://developer.apple.com/documentation/swiftui/app), [Logger](https://developer.apple.com/documentation/os/logger), [archivio senza CloudKit](https://developer.apple.com/documentation/swiftdata/modelconfiguration/cloudkitdatabase-swift.struct/none) e [Swift Testing](https://developer.apple.com/documentation/testing).

## Stato M2

Il telefono salva la prescrizione con un UUID. Il Watch risponde solo dopo il salvataggio locale. Il registratore usa un secondo UUID anche come [identificativo di sincronizzazione HealthKit](https://developer.apple.com/documentation/healthkit/hkmetadatakeysyncidentifier). La sessione outdoor usa il builder associato per durata e distanza. Chiede solo scrittura del workout e lettura della distanza al primo avvio. Il target Watch dichiara HealthKit, descrizioni di utilizzo e workout-processing. La traccia GPS esplicita, il recupero della sessione attiva e la pausa restano in M3.

Le due app condividono WatchBridge. Attivazione, ritorno in primo piano e ricezione di un contesto provocano la riconciliazione seriale. Il contenuto locale resta consultabile senza collegamento. Il bridge evita di ripubblicare lo stesso payload e continua a trasmettere il risultato locale anche in presenza di dati in ingresso incompatibili. Il codice non assume tempi di consegna. Per M2 vale ADR 006.
