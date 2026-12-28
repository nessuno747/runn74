# Registro delle decisioni architetturali

Stato comune al 28 dicembre 2026 **approvato dal proprietario**. Ogni modifica rilevante richiede una nuova voce con motivazione, conseguenze e prova di accettazione.

## ADR 001 · Monolite modulare

Due target SwiftUI e un package locale con moduli aggiunti alla prima necessità. Contratti di valore condivisi e adattatori di piattaforma ai margini. Evita duplicazione tra dispositivi e manutenzione di più package. Verificare grafo di dipendenze e build M1.

## ADR 002 · Piattaforme

Per la sola coppia di riferimento proporre iOS 27 e watchOS 27 come minimi, evitando una matrice di compatibilità con sistemi precedenti non usati. Bastano iOS 26 per creare [sessioni autonome su iPhone](https://developer.apple.com/documentation/healthkit/hkworkoutsession/init(healthstore:configuration:)) e watchOS 11 per [indici SwiftData](https://developer.apple.com/documentation/swiftdata/index(_:)-74ia2) e [unicità composta](https://developer.apple.com/documentation/swiftdata/unique(_:)). Il mirroring da solo richiede iOS 17 e watchOS 10. Dispositivi indicati dal proprietario, iPhone 16 con iOS 27.2.1 e Apple Watch SE 3 con watchOS 27.2.1. Verificare installazione su entrambi con Xcode compatibile. Se incompatibile rivalutare separatamente il registratore iPhone e gli indici prima di introdurre percorsi alternativi.

## ADR 003 · Persistenza

SwiftData locale per riepiloghi e blocchi versionati di campioni nello stesso archivio. Consente transazioni comuni con il checkpoint. Il formato dei blocchi richiede test di compatibilità dedicati. Provare il carico sintetico prima di consolidare lo schema. Se insufficiente confrontare Core Data con inserimenti in blocco a parità di carico. Evitare due database simultanei.

## ADR 004 · Autorità e trasferimento

iPhone autore del piano, dispositivo di partenza autore del risultato. WatchConnectivity per copie persistenti e ricevute, mirroring HealthKit per eventi effimeri. La consistenza differita richiede versioni e stato visibile. Collaudare consegna duplicata, fuori ordine e interrotta. [WorkoutKit](https://developer.apple.com/documentation/workoutkit) rinviato, perché la destinazione è l’app Allenamento di Apple mentre Run74 deve gestire comandi, recuperi ed esiti propri.

## ADR 005 · Feedback e dati cardiaci

Privilegiare la raccolta cardiaca. Escludere WKInterfaceDevice.play durante tale raccolta come indicato da Apple. Verificare alternative prima di promettere vibrazioni simultanee. Dare priorità ad avvisi visivi e voce sull’uscita scelta, con gestione esplicita della mancata disponibilità. Prova fisica M3 e M4.

## Decisioni del proprietario

- Dispositivi identificati e Personal Team gratuito confermato. Verificare il rinnovo settimanale sui dispositivi. Nessuna credenziale richiesta nel repository.
- Prima di M5 decidere separatamente per 5 km e distanza personalizzata. Entrambe escluse in assenza di conferma.
- Prima di M6 definire conservazione dopo cancellazione in Salute, protezione dei backup e criteri di unione fra fonti.
- Prima di M7 approvare metodologie sportive, limiti delle stime e regole per storico insufficiente dopo la verifica delle fonti.

## ADR 006 · Trasporto M2 a seduta singola

Decisione implementativa del 28 dicembre 2026 circoscritta a M2. Il [contesto applicativo sostituibile](https://developer.apple.com/documentation/watchconnectivity/wcsession/updateapplicationcontext(_:)) è sufficiente nelle due direzioni finché il telefono può creare la prossima seduta solo dopo aver registrato il risultato precedente. Ogni nuova prescrizione porta anche l’ultima ricevuta. La generazione impedisce a una consegna arretrata di riaprire una corsa terminata. Il contesto è ricostruibile dall’archivio locale e resta entro 4 KiB. Non viene inviata la cronologia.

Questa scelta restringe il protocollo generale descritto in ADR 004. Prima di introdurre più risultati in sospeso o campioni, passare alla coda persistente per evento e ai trasferimenti di file con manifest. Senza questa estensione la sostituzione del contesto potrebbe perdere dati.
