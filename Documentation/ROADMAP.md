# Roadmap e criteri di uscita

Ordine incrementale. Ogni fase richiede revisione indipendente, misure indicate in [Prestazioni](PERFORMANCE.md), prove in [Collaudo](TESTING.md) e aggiornamento dei limiti. Le prove bloccate rimangono aperte. M0 approvata il 28 dicembre 2026. M1 verificata su iPhone fisico, collaudo Watch sospeso dal proprietario. M2 in verifica su Mac e simulatori. Le attività future sono proposte.

| M | Consegna e responsabili | Evidenza necessaria |
|---|---|---|
| 0 | 01 e specialisti · Discovery e ADR | Inventario, vincoli Apple, modello, strategia e approvazione. SDK verificati in M1, firma da provare. |
| 1 | 01, 02, 03, 04 · Progetto, target, package, archivio, OSLog e test | Build dei due target e prove di riapertura archivio, migrazione di prova e carico sintetico. Verificare anche la firma sui dispositivi. |
| 2 | 02, 03, 06 · Una seduta semplice a tempo, trasferimento, registrazione reale minima e riepilogo | Predisporre su iPhone, confermare sul Watch, isolare il Watch, registrare tempo e distanza, salvare, riconnettere e vedere un solo risultato coerente. |
| 3 | 03, 06, 02 · Motore completo e iPhone autonomo | GPS, FC e altre metriche disponibili, intervalli, comandi, persistenza, recupero, Salute e aptica compatibile verificati anche dopo interruzioni. |
| 4 | 07, 06 · Audio | Due configurazioni AirPods collaudate. Documentare limiti, latenza e comportamento in assenza del telefono. |
| 5 | 02, 08 · Oggi, calendario, gare, editor e modelli | Modifica, spostamento e avvisi di carico senza alterare lo storico. Verifica accessibilità. |
| 6 | 04, 06 · Storico e dati | Prima backup e ripristino, poi GPX, TCX, CSV Strava, FIT, archivio completo e importazione Salute. Ogni formato con test separati, ripresa e deduplica. |
| 7 | 05, 04 · Pianificazione e XML | Regole documentate, output ripetibile, incertezza, approvazione e rifiuto delle revisioni, esportazione e reimportazione senza perdita. |
| 8 | 02, 08 · Analisi | Grafici limitati, split e intervalli verificati contro gli originali, percorso leggibile in modalità aereo. |
| 9 | 09, 10, 11 · Stabilizzazione | Regressioni, sicurezza, prove di corsa e confronto energetico su hardware, limiti residui comunicati e documenti aggiornati. |

## Primo incremento dopo il via libera

Verificare ambiente e coppia target. Creare un progetto senza dipendenze esterne, avviare entrambe le app e un test condiviso. Aggiungere solo lo schema necessario per una seduta e un risultato sintetico, misurare salvataggio, lettura e riavvio. Riesaminare ADR 003 prima del flusso reale M2. Nessuna interfaccia completa o generazione di piani in M1.
