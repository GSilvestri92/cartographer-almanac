# cartographer-almanac

Plugin Cartographer che dà una struttura ai concetti studiati, fuori dai progetti: un preset di Map, tre template e una skill per archiviarli.

Stato: versione 0.1.0 installata su server e client. La skill è provata in una sessione reale; resta il criterio 5, sulle pagine scadute: vedi «Stato» in `docs/spec.md`.

## Prima di lavorare

- Leggi `docs/spec.md`: requisiti, manifest, vincoli verificati, criteri di accettazione e domande aperte.
- Decisioni: un ADR per file in `docs/adr/` (`NNNN-slug.md`). Termini del dominio: `GLOSSARY.md` alla radice, solo definizioni. Nascono durante il lavoro, con la skill `grill-with-docs`: non crearli vuoti.
- Gli ADR sono vincolanti. Se una richiesta ne contraddice uno, segnalalo prima di procedere. Se un ADR e la specifica divergono, vale l'ADR e la specifica va corretta.
- Per il comportamento di Cartographer consulta la documentazione della versione installata, mai la memoria: `cartographer docs graph_context query="<parole chiave>"`.

## Struttura

- `plugin/`: solo ciò che Cartographer installa, con `cartographer-plugin.yaml` alla sua radice. Ogni file qui dentro entra nel digest e obbliga a riapprovare il plugin.
- `docs/`, `GLOSSARY.md`, `AGENTS.md`, `.claude/`: fuori dal digest. `docs/assets/demo.svg` è la demo animata del README.
- `.claude/skills/`: skill di terzi, fissate da `skills-lock.json`. Non modificarle a mano.

## Comandi

```powershell
cartographer plugin validate plugin
```

Lanciala dopo ogni modifica a `plugin/`. È offline e non installa nulla.

## Regole

- `main` è protetto: ogni modifica passa da un branch e da una pull request.
- L'approvazione di un plugin è dell'utente: mai `--yes` né `--approve-plugins` senza una sua richiesta esplicita per quel plugin.
- Non cambiare la configurazione di Meridian e non riavviarlo senza chiedere.
- Dichiara nel manifest il minimo dei permessi.
- Mai chiavi o token nei file o nei `settings`: solo variabili d'ambiente.
- Fine riga LF: il digest dipende dai byte.
- `README.md` in inglese, il resto della documentazione in italiano; manifest, codice e skill in inglese.
- Niente script: il lato server contiene solo dati (`presets/`), il lato client solo la skill.
- La skill cerca sempre un concept esistente prima di crearne uno.
