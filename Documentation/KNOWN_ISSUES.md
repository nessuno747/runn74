# Ambiente e problemi aperti

## Rilevazione locale del 28 dicembre 2026

Mac arm64, macOS 27.4 build 26D5036g, Swift e Swift Package Manager 6.4.4, Git 2.54.0, xmllint presente. Cartella inizialmente vuota, Git inizializzato su main. Circa 39 GiB disponibili al controllo, verificare spazio prima di scaricare i runtime.

Dopo la discovery, Xcode 27.3 (27C47) è stato installato e selezionato. SDK e runtime iOS e watchOS 27.3 disponibili. Instruments elenca Time Profiler, Allocations, Leaks e Power Profiler. Simulazioni su iPhone 16 e Apple Watch SE 3 da 40 mm. iPhone fisico 27.2.1 collegato, identità di firma valida. Installazione riuscita, primo avvio bloccato. Verificare su iPhone in Impostazioni → Generali → VPN e gestione dispositivo la fiducia nel proprio certificato sviluppatore. Watch fisico non ancora rilevato.

## Completamento della firma M1

1. Aprire Xcode → Settings → Accounts e aggiungere personalmente l’Apple Account gratuito.
2. Collegare l’iPhone al Mac, autorizzarlo e verificare in Window → Devices and Simulators che iPhone e Watch abbinato siano disponibili. Attivare la modalità sviluppatore se richiesta su entrambi.
3. Aprire Run74.xcodeproj. In Signing & Capabilities dei target Run74 e Run74Watch mantenere Automatically manage signing e scegliere il proprio Personal Team. Se l’identificativo non è disponibile, adeguare insieme gli ID e il riferimento WKCompanionAppBundleIdentifier. Non committare i dati dell’account. Avviare i due schemi sulle destinazioni fisiche e ripetere l’apertura senza debugger.
4. Apple elenca [HealthKit tra le capability iOS](https://developer.apple.com/help/account/reference/supported-capabilities-ios). La firma concreta di entrambi i target e gli entitlement di background restano da provare. Con [Personal Team](https://developer.apple.com/help/account/basics/about-your-developer-account) i profili scadono dopo 7 giorni e occorre ricompilare e reinstallare. Prima dell’uso continuativo collaudare rinnovo, persistenza dati e backup.

## Rischi operativi

- [iPhone autonomo](https://developer.apple.com/videos/play/wwdc2025/322/) senza sensore cardiaco esterno può non fornire FC. A telefono bloccato alcune metriche possono essere inaccessibili. Verificare comportamento con permessi limitati.
- [Avvisi aptici](https://developer.apple.com/documentation/watchkit/wkinterfacedevice/play(_:)) possono interrompere la misura cardiaca. La voce in background, l’uscita AirPods e la ripresa dei podcast richiedono prove. Il mirroring non garantisce la riproduzione.
- Recupero dopo crash condizionato alla disponibilità della sessione. Nessuna garanzia dopo riavvio, arresto forzato o esaurimento dello spazio. Conservare risultati parziali riconoscibili.
- Trasferimenti differiti senza tempo massimo garantito. Il simulatore non copre transferUserInfo. MapKit può richiedere rete, usare sempre una traccia locale disponibile offline.
- Build senza firma e migrazione sintetica verificate. Restano aperte firma, prove fisiche, ripristino da backup e misure energetiche. Xcode segnala che salta l’estrazione dei metadati AppIntents perché il framework non è collegato. M1 non implementa intenti.
