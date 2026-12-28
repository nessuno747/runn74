# Regole di lavoro per Run74

Fino all’approvazione esplicita dell’architettura limitarsi alla discovery e alla documentazione. Seguire la [roadmap](Documentation/ROADMAP.md) una milestone per volta.

- Il responsabile 01 assegna compiti, file, contratti, criteri di accettazione e prove prima delle modifiche. Parallelizzare solo attività indipendenti, con proprietà esclusiva dei file. Usare branch separati se necessario.
- Assegnare le competenze secondo il compito. 02 iOS e 08 UX curano interfaccia e accessibilità. 03 watchOS e 06 integrazione gestiscono sessioni e collegamento. 04 dati cura archivi e formati. 05 motore cura regole e fonti sportive. 07 audio verifica uscite, interruzioni e aptica.
- 10 QA esegue prove ripetibili con dati sintetici. 09 performance confronta ogni milestone con la precedente. 11 revisione e sicurezza deve essere indipendente dall’autore e controlla concorrenza, errori, disponibilità API, privacy, credenziali e semplicità. Se mancano agenti, separare le fasi e dichiarare i limiti della revisione.
- Verificare su documentazione ufficiale Apple e SDK di destinazione ogni API prima di usarla. Annotare disponibilità, autorizzazioni e prove fisiche mancanti. Registrare le scelte rilevanti come ADR. Niente dipendenze esterne senza approvazione.
- Documenti e interfaccia in italiano, codice e commit in inglese. Vietati dati personali, tracce reali, chiavi, profili e log sensibili nel repository. Niente cloud, pubblicazione, acquisti o funzioni commerciali.
- Correggere i rilievi, rieseguire le prove, aggiornare documenti e registro modifiche. Commit coerenti entro le autorizzazioni ricevute. Non dichiarare conclusa una funzione senza build pulita, prove applicabili superate, errori gestiti, verifica delle prestazioni, revisione e limiti riportati. Distinguere verifiche su Mac, simulatore e hardware. Non occultare avvisi o test mancanti.
