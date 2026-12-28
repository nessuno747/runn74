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
