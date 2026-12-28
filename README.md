# Run74

Assistente personale per la corsa su iPhone e Apple Watch. Pianificazione, registrazione e analisi locali, utilizzabili senza rete. Nessun servizio remoto richiesto.

**28 dicembre 2026 · M2 in verifica.** La versione installata sul telefono fisico resta M1. La nuova build introduce una corsa a tempo, l’invio al Watch e il riepilogo. La consegna tra dispositivi e la registrazione HealthKit devono ancora essere verificate. Non affidare a questa versione una corsa reale.

## Flusso di prova

1. Su iPhone selezionare partenza e durata, poi «Salva e invia al Watch». È ammessa una sola seduta in sospeso. La data è indicativa, l’avvio è manuale. Non sono ancora disponibili annullamento e modifica.
2. Attendere «Pronto sul Watch» prima di lasciare il telefono. Sull’orologio selezionare la corsa e premere «Avvia». Autorizzare la scrittura degli allenamenti e, se desiderato, la lettura della distanza.
3. Il raggiungimento del tempo programmato è un avviso visivo. Per finire premere «Termina» e confermare. Se il salvataggio locale fallisce, riprovare prima di uscire.
4. Verificare che il riepilogo appaia sul telefono dopo la riconnessione. Una conferma di ricezione sul telefono non implica che Salute abbia salvato la corsa.

Aprire Run74.xcodeproj in Xcode 27.3 e scegliere lo schema Run74 oppure Run74Watch. Target minimi iOS 27 e watchOS 27. La firma personale si configura in locale. Per i test del package su Mac, dalla radice eseguire `swift test --package-path Packages/Run74Kit`. I comandi per i simulatori sono nella guida di collaudo.

## Percorso di lettura

1. [Requisiti](Documentation/REQUIREMENTS.md) e [decisioni architetturali](Documentation/DECISIONS.md).
2. [Architettura e struttura prevista](Documentation/ARCHITECTURE.md), [modello dati](Documentation/DATA_MODEL.md) e [formato XML](Documentation/XML_SCHEMA.md).
3. [Milestone e criteri di uscita](Documentation/ROADMAP.md), [collaudo](Documentation/TESTING.md) e [prestazioni](Documentation/PERFORMANCE.md).
4. [Ambiente e limiti aperti](Documentation/KNOWN_ISSUES.md), [regole per gli agenti](AGENTS.md) e [registro modifiche](CHANGELOG.md).
