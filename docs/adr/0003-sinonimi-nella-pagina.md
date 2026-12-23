# I sinonimi stanno nella pagina, non in glossary.yaml

La ricerca di Cartographer è per parole e non per significato: senza sinonimi, «limitazione di frequenza» non trova «Rate limiting» e la skill creerebbe un doppione. Ogni `Concept` elenca quindi in `aliases` il termine italiano, quello inglese e la sigla. La ricerca legge anche i metadati, perciò basta questo campo, che si scrive insieme alla pagina.

## Considered Options

- **`glossary.yaml`**: è il meccanismo nativo ed estende ogni ricerca della KB. Scartato per ora perché è un file unico da tenere allineato alle pagine e non ammette la stessa parola per due concetti.

## Consequences

Cartographer non assegna un significato a `aliases`: tenerlo completo spetta alla skill. Si passa a `glossary.yaml` se le ricerche continuano a mancare pagine esistenti.
