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
