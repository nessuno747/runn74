# Registro delle modifiche

## 2026-12-28 · Milestone 0 in corso

- Inizializzato il repository Git e rilevato l’ambiente di sviluppo.
- Documentati requisiti, architettura proposta, modello dati, rischi Apple, criteri di collaudo, benchmark e bozza XML.
- In attesa di approvazione e verifica della configurazione mobile. Nessuna implementazione applicativa.

## 2026-12-28 · Architettura approvata e M1 in verifica

- Aggiunti progetto Xcode, app iPhone e Watch, package condiviso, OSLog e archivio SwiftData con migrazione.
- Verificati avvio e riavvio sui simulatori, 8 test su ciascuna piattaforma di prova e benchmark sintetico Release su Mac.
- Revisione indipendente con correzione delle esclusioni Git e gestione di un solo archivio per app. Prove aggiuntive per scritture concorrenti ed errori di apertura.
- Installazione firmata su iPhone 16 riuscita e avvio confermato dal proprietario. Prove sul Watch fisico in pausa.

## 2026-12-28 · M2 in verifica

- Aggiunta programmazione di una singola corsa a tempo su iPhone e schermata di esecuzione con HealthKit sul Watch.
- Introdotte conferme persistenti, indicazione di risultato parziale, protezione delle scritture Salute non confermate e riepilogo dell’ultima corsa.
- Superati 13 test del package su ciascuna piattaforma di prova e un test UI su iPhone simulato. Ripetuto il benchmark su Mac.
- Trasferimento sulla coppia simulata rimasto in attesa. Collaudo dei dispositivi fisici sospeso.

- Installata e avviata M2 su iPhone 16, versione locale 0.2.0 (2). Collaudo Watch ancora sospeso.
