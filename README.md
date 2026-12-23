# cartographer-almanac

Plugin per [Cartographer](https://github.com/BeppeTemp/cartographer): un preset di Map e una skill per archiviare nella KB i concetti che studi.

**Stato: progettazione.** Non c'è ancora un plugin da installare.

## Documentazione

- [Specifica](docs/spec.md): requisiti, vincoli, criteri di accettazione e domande aperte.
- [AGENTS.md](AGENTS.md): regole e comandi per gli agenti (`CLAUDE.md` lo importa).
- `docs/adr/` e `GLOSSARY.md`: decisioni e termini. Compaiono con la prima decisione e il primo termine risolti.

## Lavorare al progetto

Serve Cartographer 0.33.0 o successivo. Apri il repo in Claude Code e lancia `/grill-with-docs` sulle [domande aperte](docs/spec.md#domande-aperte): l'intervista chiude le decisioni e le scrive in `docs/adr/` e `GLOSSARY.md`.

Le skill sono in `.claude/skills/`, da [mattpocock/skills](https://github.com/mattpocock/skills), fissate da `skills-lock.json`.

## Plugin collegati

**Inset** (`cartographer-inset`) e **Sextant** (`cartographer-sextant`) sono indipendenti da Almanac, ma ne leggono i concept come ogni altra pagina della KB.

## Licenza

[MIT](LICENSE). Le skill in `.claude/skills/` seguono la licenza del loro repository.
