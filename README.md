# cartographer-almanac

Plugin per [Cartographer](https://github.com/BeppeTemp/cartographer): un preset di Map e una skill per archiviare nella KB i concetti che studi.

**Stato: versione 0.1.0, installata e in prova.** Per installarla su un'altra macchina, segui la [specifica](docs/spec.md#repository-e-installazione).

## Documentazione

- [Specifica](docs/spec.md): requisiti, vincoli, tipi e campi, procedura della skill e criteri di accettazione.
- [AGENTS.md](AGENTS.md): regole e comandi per gli agenti (`CLAUDE.md` lo importa).
- [Decisioni](docs/adr/) e [glossario](GLOSSARY.md): le scelte difficili da cambiare e i termini del dominio.

## Lavorare al progetto

Serve Cartographer 0.33.0 o successivo. Il plugin è in `plugin/`: dopo ogni modifica lancia `cartographer plugin validate plugin`. Se emerge una nuova decisione, apri il repo in Claude Code e lancia `/grill-with-docs`: l'intervista la chiude e aggiorna `docs/adr/` e `GLOSSARY.md`.

Le skill sono in `.claude/skills/`, da [mattpocock/skills](https://github.com/mattpocock/skills), fissate da `skills-lock.json`.

## Plugin collegati

**Inset** (`cartographer-inset`) e **Sextant** (`cartographer-sextant`) sono indipendenti da Almanac, ma ne leggono i concept come ogni altra pagina della KB.

## Licenza

[MIT](LICENSE). Le skill in `.claude/skills/` seguono la licenza del loro repository.
