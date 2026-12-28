# Ambiente e problemi aperti

## Rilevazione locale del 28 dicembre 2026

Mac arm64, macOS 27.4 build 26D5036g, Swift e Swift Package Manager 6.4.4, Git 2.54.0, xmllint presente. Cartella inizialmente vuota, Git inizializzato su main. Circa 39 GiB disponibili al controllo, verificare spazio prima di scaricare i runtime.

Il percorso attivo è /Library/Developer/CommandLineTools, con SDK macOS. Xcode completo non individuato nelle applicazioni o tramite Spotlight. xcodebuild -version e -showsdks falliscono perché richiedono Xcode. simctl, devicectl e xctrace non trovati. Nessun runtime, SDK mobile, abbinamento o modello fisico verificato. Nessuna identità di firma valida trovata da security find-identity, nessun profilo mobileprovision nelle due directory standard. Il proprietario ha confermato Personal Team gratuito e indicato iPhone 16 con iOS 27.2.1 e Apple Watch SE 3 con watchOS 27.2.1. Questi dati provengono dalle schermate fornite, senza verifica tramite Xcode.

## Preparazione per M1

1. Installare [Xcode compatibile](https://developer.apple.com/support/xcode/) dal Mac App Store o da Apple Developer. Aprirlo e completare la prima configurazione. In Settings → Components installare [supporto e simulatori iOS e watchOS](https://developer.apple.com/documentation/xcode/downloading-and-installing-additional-xcode-components). In Locations selezionare i Command Line Tools dell’Xcode completo.
2. Per l’hardware aggiungere personalmente l’Apple Account in Settings → Accounts. Collegare l’iPhone con Watch abbinato, autorizzare il Mac e abilitare la modalità sviluppatore sui dispositivi se richiesta. Nessun account applicativo necessario.
3. Dopo approvazione il team verificherà xcodebuild -version, xcodebuild -showsdks, xcrun simctl list runtimes, xcrun devicectl list devices e xcrun xctrace list templates. Nei due target configurare firma automatica, identificativi compatibili e capability necessarie per fase. Controllare i profili effettivi e provare installazione e lancio senza debugger.
4. Apple elenca [HealthKit tra le capability iOS](https://developer.apple.com/help/account/reference/supported-capabilities-ios). La firma concreta di entrambi i target e gli entitlement di background restano da provare. Con [Personal Team](https://developer.apple.com/help/account/basics/about-your-developer-account) i profili scadono dopo 7 giorni e occorre ricompilare e reinstallare. Prima dell’uso continuativo collaudare rinnovo, persistenza dati e backup.

## Rischi operativi

- [iPhone autonomo](https://developer.apple.com/videos/play/wwdc2025/322/) senza sensore cardiaco esterno può non fornire FC. A telefono bloccato alcune metriche possono essere inaccessibili. Verificare comportamento con permessi limitati.
- [Avvisi aptici](https://developer.apple.com/documentation/watchkit/wkinterfacedevice/play(_:)) possono interrompere la misura cardiaca. La voce in background, l’uscita AirPods e la ripresa dei podcast richiedono prove. Il mirroring non garantisce la riproduzione.
- Recupero dopo crash condizionato alla disponibilità della sessione. Nessuna garanzia dopo riavvio, arresto forzato o esaurimento dello spazio. Conservare risultati parziali riconoscibili.
- Trasferimenti differiti senza tempo massimo garantito. Il simulatore non copre transferUserInfo. MapKit può richiedere rete, usare sempre una traccia locale disponibile offline.
- Nessuna compilazione, prova fisica, misura energetica o verifica di migrazione ancora eseguita. La documentazione online andrà confrontata con gli SDK installati prima di ogni implementazione.
