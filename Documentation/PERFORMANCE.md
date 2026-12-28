# Prestazioni e autonomia

Obiettivi iniziali da validare. Nessuna misura applicativa disponibile in M0. Usare build Release senza debugger su hardware reale, riportando versione, temperatura indicativa, modalità energetica, stato di carica, dimensioni archivio e configurazione sensori. Tenere separati i tempi di simulazione.

| Metrica | Soglia proposta | Metodo |
|---|---|---|
| Avvio a freddo iPhone e Watch | rispettivamente < 1 s e < 2 s | Dal lancio senza processo attivo al primo comando utilizzabile. Distinguere primo avvio, permessi e riapertura. |
| Fluidità | 60 FPS dove supportati | Scorrimento di calendario, storico e grafici, rilevare scatti e frame persi |
| Interazione locale | < 100 ms | Dal comando alla conferma visibile |
| Calendario | < 100 ms | Intervallo settimanale e mensile fino ai valori per UI, sia a cache fredda che calda |
| Piano | < 2 s | Dallo storico aggregato alla proposta di 16 settimane |
| Memoria iPhone e Watch | < 100 MB ordinari e < 50 MB durante la corsa | Impronta residente e picco separati, crescita nel tempo e dopo chiusura |
| Dipendenze obbligatorie | zero rete e zero backend | Avvio, piano, corsa e analisi offline con cartografia disattivata |

## Protocollo

- Confrontare stesso modello e sistema, almeno 10 avvii e 30 iterazioni per operazioni brevi. Pubblicare mediana, p95 e massimo con numerosità. Usare p95 come criterio preliminare per le latenze. Tenere separati i risultati per dispositivo.
- Carico sintetico progressivo con 100, 1.000 e 10.000 attività, fino a un milione di campioni su iPhone. Sul Watch solo sedute imminenti e simulazione a 1 Hz di 120 minuti più eventuali trasferimenti pendenti. Aumentare il numero di sessioni per verificare la memoria a parità di pagina.
- [XCTest](https://developer.apple.com/documentation/xctest/performance-tests) per regressioni automatiche ove supportate. Instruments con Time Profiler, Allocations, Leaks, strumenti di fluidità ed Energy Log o equivalente effettivamente installato. Controllare lavoro sul thread principale, numero di risvegli, I/O, byte trasferiti e lacune nei campioni.
- Confrontare ogni milestone con l’ultima build misurata. Indagare ogni superamento o peggioramento ripetibile. Verificare sempre precisione e recupero prima di ridurre frequenze o scritture.

## Controlli per fase

| M | Verifica aggiuntiva |
|---|---|
| 0 | Definizione del carico, inventario strumenti e lacune |
| 1 | Avvio, memoria di base, query, scrittura blocchi e migrazioni |
| 2 | Tempo fino a disponibilità locale, byte, retry e duplicati |
| 3 | CPU e memoria con GPS e FC, checkpoint, perdita massima e autonomia |
| 4 | Latenza voce, risvegli, autonomia con e senza audio |
| 5 | Calendario, interazioni e fluidità |
| 6 | Record al secondo, memoria, annullamento e ripresa |
| 7 | Durata e memoria per generazione e revisione |
| 8 | Tempo al primo grafico, punti renderizzati e scorrimento |
| 9 | Intera matrice e confronto energetico finale |

## Batteria

Confrontare Run74 e Allenamento Apple in sessioni distinte da 30, 60 e 120 minuti, almeno tre coppie per durata, alternando l’ordine. Stesso Watch, percorso comparabile, GPS, FC, schermo sempre attivo, connettività, condizioni meteo e audio equivalenti. Prima prova senza audio, poi ripetere lo scenario abituale. Separare le prove con profiler da quelle di consumo. Misurare anche il telefono quando usato per la voce.

Registrare per prova carica iniziale e finale, durata, punti percentuali persi e normalizzati per ora, mediana e intervallo per gruppo, disconnessioni e lacune di tracciamento. Esplicitare l’incertezza del livello batteria arrotondato, soprattutto sui 30 minuti. Nessun vantaggio energetico dichiarato senza dati comparabili.

## Prima misura M1 · 28 dicembre 2026

Mac arm64 macOS 27.4, Xcode 27.3, Release, archivio temporaneo su disco. Comando dalla cartella Packages/Run74Kit con `swift build -c release --product StoreBenchmark` seguito da `/usr/bin/time -l .build/release/StoreBenchmark`. Un’esecuzione durante altre attività di sviluppo. 10.000 sedute, 10.000 attività, 10.000 blocchi da 1.600 byte equivalenti per volume a un milione di record sintetici da 16 byte. Ogni blocco ha un proprio salvataggio. Nessun caricamento dell’intero archivio in memoria.

| Misura | Esito |
|---|---|
| Popolamento incluso avvio | 22,44 s |
| Riapertura e lettura ultima attività con blocco | 11,08 ms |
| 7 giorni, 30 intervalli, mediana / p95 / max | 0,43 / 1,77 / 1,80 ms |
| 31 giorni, 30 intervalli, mediana / p95 / max | 1,05 / 1,54 / 1,58 ms |
| Picco RSS del processo benchmark | 23.822.336 byte |

Le query misurano il ritorno dei valori di dominio, senza rendering. Riapertura nello stesso processo, cache del sistema non svuotata. Prova favorevole al mantenimento di SwiftData per M2. Questi tempi non misurano l’avvio delle app, il consumo del Watch o l’elaborazione di un milione di misurazioni reali. Confronti per taglia, avvio a freddo, Instruments ed energia su hardware restano aperti.

## M2 · 28 dicembre 2026

Ripetuto StoreBenchmark Release su Mac con lo stesso carico sintetico di M1 e schema aggiornato. Popolamento 5,42 s, riapertura e lettura 1,58 ms. Su 30 intervalli, p95 di 0,23 ms per sette giorni e 0,28 ms per 31 giorni. Picco RSS 24.117.248 byte, circa 0,3 MB sopra M1. Nessuno sforamento della soglia preliminare per query. La diversa attività del Mac durante le due prove impedisce di attribuire il miglioramento dei tempi al codice.

Il limite di 4096 byte è verificato in ricezione. Non sono stati misurati durata di consegna, costo radio, ritentativi effettivi o tempo di disponibilità sul Watch. La prova del trasporto sul simulatore è rimasta in attesa di attivazione. Nessuna conclusione sulle prestazioni fisiche.
