# Registro delle decisioni architetturali

Stato comune al 28 dicembre 2026 **proposto, in attesa di approvazione**. Ogni modifica rilevante richiede una nuova voce con motivazione, conseguenze e prova di accettazione.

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

- Dispositivi identificati e Personal Team gratuito confermato. Occorre approvare gli ADR tenendo conto del rinnovo settimanale della firma. Nessuna credenziale richiesta nel repository.
- Prima di M5 decidere separatamente per 5 km e distanza personalizzata. Entrambe escluse in assenza di conferma.
- Prima di M6 definire conservazione dopo cancellazione in Salute, protezione dei backup e criteri di unione fra fonti.
- Prima di M7 approvare metodologie sportive, limiti delle stime e regole per storico insufficiente dopo la verifica delle fonti.
