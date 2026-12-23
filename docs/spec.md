# Specifica di Almanac

Fonte: [proposta di requisito](https://claude.ai/artifact/9ByRPAXPsr88goqcyyA1bZ#0c2df610-74ea), letta il 2026-12-23. Le parti segnate **Verifica** vengono dal controllo fatto lo stesso giorno sulla documentazione di Cartographer 0.33.0, la versione installata.

Almanac aggiunge alla KB un posto per ciò che studi e una procedura per archiviarlo. Il motore ha già un `type` obbligatorio su ogni pagina, e gli ADR sono già `type: Decision`: manca una convenzione per i concetti generali. L'almanacco nautico raccoglie dati già calcolati, da consultare senza rifare i conti.

## Manifest

```yaml
schema: 2
name: almanac
version: 0.1.0
display_name: Almanac
description: A map preset for studied concepts and a skill that files them.
cartographer: ">=0.33.0"
components:
  client:
    sdk: {artifacts: 1}
  server:
    sdk: {presets: 1}
```

## Contenuto

| Pezzo | Lato | Percorso in `plugin/` | Cosa contiene |
|---|---|---|---|
| Preset `knowledge` | Meridian | `presets/knowledge/preset.yaml` | Una Map che accetta solo `Concept`, `Summary`, `Reference` e `Note`, con `status` e `tags` obbligatori |
| Template `concept` | Meridian | `presets/knowledge/templates/concept.md` | Sezioni: in breve, perché conta, dove l'ho applicato, fonti |
| Skill `almanac-capture` | Compass | `skills/almanac-capture/SKILL.md` | La procedura che l'agente segue quando dici «salva questo concetto» |

Il preset si applica una volta per ogni Map tematica, per esempio `data-architecture` e `martech`. L'agente legge `preset_list`, scrive il template con `artifact_write` e chiama `map_create`.

## Procedura della skill

1. Cerca se il concetto esiste già. Se c'è, aggiorna quella pagina.
2. Registra le fonti con `source_register`, che riconosce i doppioni.
3. Scrive il concept dal template, con le parole dell'utente e il link alle fonti.
4. Lo collega ai progetti che lo usano. Per esempio, `wedding/decision-locmem-throttle` punta a un concept «rate limiting».
5. Registra ciò che resta aperto come `Contradiction` di tipo `open_question`.

**Risparmio di token.** Rileggere un concept già sintetizzato evita di rifare la ricerca, e vale per ogni agente collegato alla KB. Il rischio è la conoscenza che invecchia: ogni concept porta la data delle fonti, e la skill la controlla prima di riusarlo.

## Vincoli di piattaforma

**Verifica** su Cartographer 0.33.0:

- Un preset è un dato che un agente applica una volta, con i permessi di chi chiama. Aggiornare il plugin non cambia le Map già create.
- `presets: 1` basta finché il preset non include dashboard, che richiedono il livello 2.
- La skill arriva a livello globale su ogni client collegato, non per singolo progetto.
- Un plugin non può dare a una skill il nome di una già inclusa in Cartographer.

## Repository e installazione

Il plugin sta in `plugin/` e non alla radice, perché Cartographer include nel digest anche i file che non riconosce: con il plugin alla radice, ogni modifica alla documentazione obbligherebbe a riapprovarlo. In cambio si installa dalla cartella clonata e non da un URL git, che vuole il manifest alla radice.

I due lati si installano separatamente:

- **Server** (preset e template): `cartographer plugin vendor plugin --to <plugins_dir>`, poi il digest nella configurazione di Meridian e un riavvio.
- **Client** (skill), su ogni macchina: `cartographer plugin install <cartella plugin>`, approvazione dell'utente, poi `cartographer sync`.

```yaml
plugins_dir: <cartella assoluta>
plugins:
  almanac:
    digest: <digest>
```

## Criteri di accettazione

1. `cartographer plugin validate plugin` passa.
2. La skill, usata due volte sullo stesso concetto, aggiorna la pagina e non ne crea una seconda.

## Stato

Secondo la proposta, un prototipo minimo supera `plugin validate` e Meridian ne ha servito il preset. Il prototipo non è in questo repo. La skill è da provare.

## Domande aperte

1. **Quali Map tematiche creare per prime?**
2. **Quando è vecchio un concept?** La skill controlla la data delle fonti, ma la proposta non fissa una soglia né cosa fare quando è superata.
3. **Quali valori ammette `status`?** Va deciso se riusare la convenzione della KB (`active`, `open`, `in-progress`, `blocked`, `done`).
4. **Che confine c'è con `cartographer-kb-ingest`?** Quella skill registra già una fonte e ne fonde il contenuto nelle pagine: `almanac-capture` può richiamarla o restarne separata.
