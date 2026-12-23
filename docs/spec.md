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
| Preset `knowledge` | Meridian | `presets/knowledge/preset.yaml` | Il contratto di una Map tematica: tipi, campi obbligatori, valori ammessi e template |
| Template `concept` | Meridian | `presets/knowledge/templates/concept.md` | Un'idea spiegata |
| Template `knowledge-reference` | Meridian | `presets/knowledge/templates/knowledge-reference.md` | Dati da consultare, e la panoramica della Map |
| Template `open-question` | Meridian | `presets/knowledge/templates/open-question.md` | Una domanda aperta |
| Skill `almanac-capture` | Compass | `skills/almanac-capture/SKILL.md` | La procedura che l'agente segue quando dici «salva questo concetto» |

Il preset si applica una volta per ogni Map tematica. L'agente legge `preset_list`, scrive i template con `artifact_write` e chiama `map_create`. Se nella KB esiste già un template con lo stesso nome ma contenuto diverso, si ferma e chiede. Per questo il template delle `Reference` non si chiama `reference`: quel nome è già usato da altre Map.

## Tipi e campi

La Map ammette tre tipi. I primi due sono contenuto, il terzo registra ciò che manca ([ADR 0001](adr/0001-due-tipi-di-contenuto.md)).

| Tipo | Quando si usa | Campi obbligatori | Template |
|---|---|---|---|
| `Concept` | Spiega un'idea: cos'è e perché conta | `status`, `tags`, `provenance`, `review_after`, `aliases` | `concept` |
| `Reference` | Raccoglie dati da consultare: tabelle, comandi, limiti, formule | `status`, `tags`, `provenance`, `review_after` | `knowledge-reference` |
| `Contradiction` | Registra una domanda aperta a cui si vuole tornare. I dubbi minori restano nel testo | `contradiction_kind`, `resolution_status`, `involves` | `open-question` |

I campi si dichiarano tipo per tipo e non con `*`, perché una `Contradiction` non usa `status`.

Valori ammessi:

- `status`, per `Concept` e `Reference`: `active` (valida), `deprecated` (non più valida, senza sostituto), `superseded` (sostituita da un'altra pagina). Un concetto capito a metà è `active`, con una domanda aperta collegata.
- `resolution_status`, per `Contradiction`: `open`, `resolved`, `wontfix`.

`provenance` elenca gli ID delle pagine `Source`. Accetta anche testo libero, per esempio «esperienza diretta su wedding».

Sezioni dei template:

| Template | Obbligatorie | Facoltative |
|---|---|---|
| `concept` | In breve, Perché conta | Dove l'ho applicato, Da non confondere con, Domande aperte |
| `knowledge-reference` | Nessuna: sezioni libere | |
| `open-question` | Domanda, Cosa manca per rispondere | |

Non c'è una sezione «Fonti», perché ripeterebbe `provenance`. «Domande aperte» contiene solo link alle `Contradiction`.

**Lingua.** Le pagine sono in italiano, con il titolo in inglese quando è il termine d'uso, per esempio «Rate limiting». Cartographer 0.33.0 non dà regole sulla lingua dei contenuti.

## Dove va una pagina

Una pagina sta in una Map tematica se resterebbe vera e utile anche senza il progetto in cui è nata; altrimenti sta nella Map del progetto ([ADR 0002](adr/0002-confine-tra-map-tematica-e-di-progetto.md)). Per esempio, «Rate limiting» è tematica, mentre `wedding/decision-locmem-throttle` resta in `wedding` e la richiama.

- **Due Map adatte**: la pagina sta dove l'utente la cercherebbe per prima, e la panoramica dell'altra la collega. Mai due copie.
- **Nessuna Map adatta**: la skill propone di crearne una dal preset e aspetta il consenso. Mai una Map «varie».
- **Pagine di progetto esistenti**: non si migrano. La skill le modifica solo con il consenso dell'utente, anche per aggiungere un link.

Ogni Map tematica si apre con una **panoramica**: una `Reference` che collega tutti i `Concept` e le `Reference` della Map, con «panoramica della Map» in `provenance` e una scadenza di 12 mesi. Le pagine non la richiamano: una riga uguale in ogni pagina verrebbe segnalata come `repeated_fact`.

## Procedura della skill

La skill scrive solo su richiesta dell'utente. Durante altri lavori può proporre in una riga di salvare un concetto riutilizzabile, anche più volte per sessione, purché siano concetti diversi. Non ripropone quelli già accettati o rifiutati.

1. **Cerca** in tutta la KB il termine italiano, quello inglese, la sigla e i sinonimi, poi legge i candidati ([ADR 0003](adr/0003-sinonimi-nella-pagina.md)).
2. **Decide** se il concetto è nuovo, con la tabella qui sotto.
3. **Registra le fonti** con `source_register`, che riconosce i doppioni. Se il journal `sources` manca, lo segnala e chiede: non lo crea da sola.
4. **Scrive** la pagina dal template, con le parole dell'utente. Nella stessa scrittura aggiunge la voce nell'indice e il link dalla panoramica.
5. **Collega i progetti** che usano il concetto in «Dove l'ho applicato», e propone il link inverso nelle pagine di progetto.
6. **Registra le domande aperte** come `Contradiction` di tipo `open_question`, collegate dal concetto.

| Cosa trova | Cosa fa |
|---|---|
| Stessa definizione, altro nome | Aggiorna la pagina e aggiunge il nome ad `aliases` |
| Caso particolare («token bucket» rispetto a «rate limiting») | Nuova pagina se ha una definizione propria, altrimenti una sezione `###` in quella esistente |
| Concetto confinante («throttling» e «rate limiting») | Due pagine, collegate tra loro in «Da non confondere con» |
| Dubbio | Chiede all'utente e non scrive |

### Scadenza

La skill propone la data di `review_after`:

- **24 mesi** per i principi stabili;
- **12 mesi** di norma;
- **6 mesi** per ciò che dipende da versioni, prezzi o prodotti.

A data superata la skill usa comunque la pagina, ma avvisa. Ricontrolla le fonti solo se l'utente accetta, e sposta la data solo dopo il controllo.

**Risparmio di token.** Rileggere un concept già sintetizzato evita di rifare la ricerca, e vale per ogni agente collegato alla KB.

### Confine con `cartographer-kb-ingest`

Le due skill restano separate e nessuna richiama l'altra. `cartographer-kb-ingest` parte da una fonte e ne assorbe il contenuto; `almanac-capture` parte da un concetto e registra le fonti che cita, senza distillarle per intero. Se l'utente chiede di salvare un documento intero, `almanac-capture` lo indirizza a `cartographer-kb-ingest`.

## Vincoli di piattaforma

**Verifica** su Cartographer 0.33.0:

- Un preset è un dato che un agente applica una volta, con i permessi di chi chiama. Aggiornare il plugin non cambia le Map già create.
- `presets: 1` basta finché il preset non include dashboard, che richiedono il livello 2.
- La skill arriva a livello globale su ogni client collegato, non per singolo progetto.
- Un plugin non può dare a una skill il nome di una già inclusa in Cartographer.
- Una Map con `concept_types` segnala ogni tipo non elencato, `Contradiction` compreso.
- Se una Map dichiara dei template, ogni sua pagina deve seguirne uno. Le sezioni non previste dal template sono segnalate, salvo `x-template.open_sections: true`.
- Una pagina senza link in entrata né in uscita viene rifiutata, e l'indice della Map non conta. La documentazione chiede un link in entrata, ma nella prova del 2026-12-23 ne è bastato uno in uscita. Fa eccezione l'unica pagina di una Map.
- La stessa riga in più pagine è segnalata come `repeated_fact`.
- `source_register` scrive in un journal, di default `sources`, e non lo crea.
- `supersede` è rifiutato finché una pagina valida, panoramica compresa, collega quella da ritirare. Con `deprecated` va tolta a mano anche la voce nell'indice.
- `supersede` scrive `status: superseded`. `archived` significa «finito e già riversato altrove», non «sbagliato».
- `review_after` accetta solo `YYYY-MM-DD` o una data RFC 3339. Una data passata è segnalata come `stale_claim`.
- La ricerca è per parole e legge anche il frontmatter. Alla creazione di una pagina, Cartographer segnala solo i titoli quasi uguali.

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

Dopo l'installazione, una volta sola per KB:

1. Creare il journal `sources`, se manca.
2. Applicare il preset per creare `data-architecture`, l'unica Map iniziale. `martech` nasce con il suo primo concetto.
3. Scrivere la panoramica della Map.

## Criteri di accettazione

1. `cartographer plugin validate plugin` passa.
2. La skill, usata due volte sullo stesso concetto, aggiorna la pagina e non ne crea una seconda.
3. Lo stesso concetto, salvato prima in italiano e poi in inglese, resta una pagina sola.
4. Un concetto simile ma distinto produce due pagine collegate tra loro.
5. Una pagina scaduta provoca un avviso, e la data non cambia senza un controllo delle fonti.
6. Applicare il preset lascia intatti i template già presenti nella KB.

## Stato

La versione 0.1.0 è in `plugin/` ed è installata dal 2026-12-23 sul server e su un client, con Cartographer 0.33.1. Nella KB ci sono il journal `sources` e le Map `data-architecture`, per ora con la sola panoramica, e `infrastruttura`, nata con i primi concetti.

Provata lo stesso giorno su un Meridian 0.33.0 temporaneo, chiamando gli strumenti nell'ordine previsto dalla skill:

- **Superati**: criteri 1 e 6.

Poi la skill è stata usata in sessioni reali con Claude Code, sulla KB vera:

- **Superati**: criteri 2, 3 e 4. «Rate limiting», chiesto di nuovo come «limitazione di frequenza», è rimasto una pagina sola con il nome italiano aggiunto ad `aliases`. «Throttling» ha avuto una pagina propria, collegata alla prima in entrambe le direzioni.
- **Da provare**: criterio 5 in una sessione reale. Sul lato piattaforma è verificato: una data superata è segnalata. Restano da provare anche gli altri agenti.

## Domande aperte

Nessuna.
