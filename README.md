# cartographer-almanac

Plugin per [Cartographer](https://github.com/BeppeTemp/cartographer): un preset di Map e una skill per archiviare nella KB i concetti che studi.

**Stato: decisioni chiuse, plugin da scrivere.** Non c'è ancora nulla da installare.

## Documentazione

- [Specifica](docs/spec.md): requisiti, vincoli, tipi e campi, procedura della skill e criteri di accettazione.
- [AGENTS.md](AGENTS.md): regole e comandi per gli agenti (`CLAUDE.md` lo importa).
- [Decisioni](docs/adr/) e [glossario](GLOSSARY.md): le scelte difficili da cambiare e i termini del dominio.

## Lavorare al progetto

Serve Cartographer 0.33.0 o successivo. Il prossimo passo è scrivere `plugin/` seguendo la [specifica](docs/spec.md). Se emerge una nuova decisione, apri il repo in Claude Code e lancia `/grill-with-docs`: l'intervista la chiude e aggiorna `docs/adr/` e `GLOSSARY.md`.

Le skill sono in `.claude/skills/`, da [mattpocock/skills](https://github.com/mattpocock/skills), fissate da `skills-lock.json`.

## Plugin collegati

**Inset** (`cartographer-inset`) e **Sextant** (`cartographer-sextant`) sono indipendenti da Almanac, ma ne leggono i concept come ogni altra pagina della KB.
