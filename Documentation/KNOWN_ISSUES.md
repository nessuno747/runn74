# Ambiente e problemi aperti

## Rilevazione locale del 28 dicembre 2026

Mac arm64, macOS 27.4 build 26D5036g, Swift e Swift Package Manager 6.4.4, Git 2.54.0, xmllint presente. Cartella inizialmente vuota, Git inizializzato su main. Circa 39 GiB disponibili al controllo, verificare spazio prima di scaricare i runtime.

Dopo la discovery, Xcode 27.3 (27C47) è stato installato e selezionato. SDK e runtime iOS e watchOS 27.3 disponibili. Instruments elenca Time Profiler, Allocations, Leaks e Power Profiler. Simulazioni su iPhone 16 e Apple Watch SE 3 da 40 mm. iPhone fisico 27.2.1 collegato, identità di firma valida. Installazione riuscita e avvio confermato dal proprietario. Collaudo sul Watch fisico in pausa.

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

## M2 · Verifiche aperte

- I simulatori risultano abbinati, ma nel tentativo di trasferimento la seduta è rimasta in attesa sul telefono. Il servizio wcd ha segnalato errori di enumerazione delle app e di connessione ad appconduitd. Non è stata dimostrata la causa. Nessuna prova del trasporto su hardware fisico o della sessione con sensori. M2 è installata su iPhone. Collaudo Watch sospeso.
- La seduta resta bloccata in attesa se il Watch è indisponibile. M2 non prevede annullamento, sostituzione o riconciliazione dopo azzeramento dell’iPhone. Non disinstallare con risultati pendenti.
- Una terminazione anomala prima del salvataggio locale può perdere la corsa. Il tentativo di risalvataggio dopo un errore locale è disponibile finché la vista è aperta. Le interruzioni ricevute dal delegato producono un risultato parziale quando possibile.
- Il marcatore di scrittura in Salute sopravvive al riavvio. Se manca la conferma, il messaggio può permanere anche quando Salute ha salvato correttamente. Riconciliazione automatica ancora da implementare. Non riscrivere alla cieca.
- Verificare la firma del Watch con HealthKit e la disponibilità delle metriche a polso abbassato prima di usare la nuova build sul campo.
