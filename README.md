# Run74

Assistente personale per la corsa su iPhone e Apple Watch. Pianificazione, registrazione e analisi locali, utilizzabili senza rete. Nessun servizio remoto richiesto.

**28 dicembre 2026 · M1 in verifica.** Architettura approvata. Le due app aprono un archivio locale e mostrano lo stato di inizializzazione con possibilità di riprovare. La registrazione delle corse è prevista da M2. Non usare questa versione per un allenamento.

Aprire Run74.xcodeproj in Xcode 27.3 e scegliere lo schema Run74 oppure Run74Watch. Target minimi iOS 27 e watchOS 27. La firma personale si configura in locale. Per i test del package su Mac, dalla radice eseguire `swift test --package-path Packages/Run74Kit`. I comandi per i simulatori sono nella guida di collaudo.

## Percorso di lettura

1. [Requisiti](Documentation/REQUIREMENTS.md) e [decisioni architetturali](Documentation/DECISIONS.md).
2. [Architettura e struttura prevista](Documentation/ARCHITECTURE.md), [modello dati](Documentation/DATA_MODEL.md) e [formato XML](Documentation/XML_SCHEMA.md).
3. [Milestone e criteri di uscita](Documentation/ROADMAP.md), [collaudo](Documentation/TESTING.md) e [prestazioni](Documentation/PERFORMANCE.md).
4. [Ambiente e limiti aperti](Documentation/KNOWN_ISSUES.md), [regole per gli agenti](AGENTS.md) e [registro modifiche](CHANGELOG.md).
