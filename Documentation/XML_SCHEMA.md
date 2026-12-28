# Contratto XML preliminare

Proposta per M7. Nessuno schema XSD o parser è ancora implementato. Gli esempi sono bozze di scambio per strumenti esterni, controllate con xmllint per buona formazione, ancora prive di validazione XSD.

Namespace urn:run74:training:1, versione maggiore obbligatoria. Radici plan o workout. UUID stabili, date civili ISO e fuso IANA sul piano. Passi ordinati con un solo criterio di fine tra seconds, meters e manual. Ritmo in secondi/km, FC in battiti/minuto. Blocchi repeat con count positivo senza annidamento. Un workout autonomo usa lo stesso contenuto della seduta inclusa in un piano e può omettere la data.

```xml
<plan xmlns="urn:run74:training:1" version="1"
      id="00000000-0000-4000-8000-000000000001" timeZone="Europe/Rome">
  <workout id="00000000-0000-4000-8000-000000000002" date="2027-01-12" type="intervals">
    <step role="warmup" seconds="600"/>
    <repeat count="3">
      <step role="work" meters="400" paceMin="300" paceMax="330"/>
      <step role="recovery" seconds="120"/>
    </repeat>
    <step role="cooldown" manual="true"/>
  </workout>
</plan>
```

```xml
<workout xmlns="urn:run74:training:1" version="1"
         id="00000000-0000-4000-8000-000000000003" type="easy">
  <step role="work" seconds="1200"/>
</workout>
```

Prima di abilitare lo scambio pubblicare XSD e regole semantiche equivalenti nel lettore nativo. Verificare ID, date, unità, valori positivi, estremi ordinati, dimensione e numero di passi espansi. Rifiutare DTD, entità esterne, riferimenti remoti, versioni sconosciute e documenti ambigui. Parsing incrementale, anteprima e conferma prima di attivare un piano. Provare andata e ritorno, input malformato, errori con posizione e nessuna modifica parziale al piano attivo.
