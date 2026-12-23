<div align="center">

# 📖 Almanac

**Study it once. Find it again under any name.**

A [Cartographer](https://github.com/BeppeTemp/cartographer) plugin that gives the concepts you study<br>a place in your knowledge base, outside any single project.

![Version 0.2.1](https://img.shields.io/badge/version-0.2.1-1f3a5f)
![Cartographer 0.33.0 or later](https://img.shields.io/badge/cartographer-%E2%89%A5%200.33.0-c2760c)
![Permissions: none](https://img.shields.io/badge/permissions-none-15803d)
[![MIT license](https://img.shields.io/badge/license-MIT-666666)](LICENSE)

<img src="docs/assets/demo.svg" width="880" alt="You ask your agent to save the concept of rate limiting. It finds no page, so it writes one. A month later you ask in Italian to save limitazione di frequenza with a new detail. The agent finds the same page and updates it: two names, one page.">

</div>

A nautical *almanac* collects values worked out once, so nobody has to redo the math at sea. This one does the same for what you learn: your agent files it once, and every agent connected to the knowledge base (KB) can reuse it.

## 🎬 What the demo shows

1. 💬 **You ask.** "Save this concept: rate limiting."
2. 🔎 **The agent looks first.** It searches for every name of the concept, in your language and in English. There is no page yet, so it writes one.
3. 🔁 **You ask again, under another name.** A month later it is "limitazione di frequenza", with a new detail.
4. ✅ **Still one page.** The agent recognizes the concept and updates the page it already has.

The demo is an illustration, not a recording.

## ✨ Features

| | |
|---|---|
| 🪪 **One concept, one page** | Synonyms, translations and acronyms are kept on the page, so a search finds it under any of them. |
| 🧭 **Neighbors, not duplicates** | Similar concepts, such as *throttling* and *rate limiting*, get two pages that link to each other and say how they differ. |
| 📚 **Sources included** | Every page says where its content comes from. |
| ⏳ **Knowledge that expires** | Every page has a review date: 24, 12 or 6 months away, depending on how fast the subject changes. |
| 🌍 **Your language** | Each map has one language, and you can ask in any. Headings come in English and Italian. |
| ❓ **Open questions** | What you still don't know is recorded and linked to its concept. |
| ✋ **You decide** | The skill tells the agent to write only when you ask. During other work it may only suggest saving something. |

## 🧩 What's inside

| | Piece | What it does |
|---|---|---|
| 🗺️ | Two presets | `knowledge-en` and `knowledge-it`: the rules of a thematic map, with English or Italian headings |
| 📝 | Templates | One for concepts, one for reference data and one for open questions |
| 🤖 | `almanac-capture` skill | The procedure your agent follows to file a concept |

### Where does a page go?

```mermaid
flowchart LR
    A["💡 Something<br/>you learned"] --> B{"Still true and useful<br/>without the project?"}
    B -- yes --> C["🗺️ Thematic map"]
    B -- no --> D["📁 Project map"]
    B -- partly --> E["✂️ Split it:<br/>idea and decision"]
    E --> C
    E --> D
```

## 📦 Install

You need Cartographer 0.33.0 or later and access to the configuration of its server, Meridian. Almanac has two sides, and you install both.

**1.** Clone the latest release and open its folder:

```sh
git clone --branch v0.2.1 https://github.com/GSilvestri92/cartographer-almanac.git
cd cartographer-almanac
```

**2.** 🖥️ **Server.** Copy the plugin to your plugins folder. The command prints its digest:

```sh
cartographer plugin vendor plugin --to <plugins_dir>
```

Approve it by adding that digest to the Meridian configuration, then restart Meridian:

```yaml
plugins_dir: <absolute path>
plugins:
  almanac:
    digest: <digest>
```

**3.** 🤖 **Client.** On every computer you use, install the skill, approve it when asked, and sync your agents:

```sh
cartographer plugin install ./plugin
cartographer sync
```

**4.** 🗺️ **First map.** Start a new agent session and ask: **"Create a thematic map for data architecture"**, or for the subject you study.

To update, run `git fetch --tags`, check out the tag of the [new release](https://github.com/GSilvestri92/cartographer-almanac/releases), then repeat steps 2 and 3: every version has a new digest. Your maps and their templates stay as they are. Maps created with 0.1.0 are Italian and keep working as they are.

## 💬 Ask your agent

| You say | What happens |
|---|---|
| "Save this concept: rate limiting" | Creates the page, or updates the one you have |
| "File this table of HTTP status codes" | Saves it as reference data |
| "Create a thematic map for machine learning" | Proposes a language, then creates the map from its preset |

To absorb a whole document, use Cartographer's own `cartographer-kb-ingest` skill instead.

> [!NOTE]
> 🌍 **Another language?** Use an English map: its headings stay in English, and the text can be in your language. A map's language is chosen when you create it.

## 🚧 Status

Version 0.2.1 is an early release. The presets, the templates and the sequence of KB calls behind the skill have been tested on a temporary KB, on Windows, with an English and an Italian map side by side. In a first real session with Claude Code, version 0.1.0 of the skill kept one page for a concept asked for in English and then in Italian, and gave a similar concept its own linked page. Still to be tested in real use: this version of the skill, a page past its review date, and other agents. The [specification](docs/spec.md) has the details.

## 🧑‍💻 Development

```sh
cartographer plugin validate plugin
```

Run it after every change in `plugin/`. It works offline and installs nothing. Every pull request runs it too, and checks that the two presets match.

📚 **Documentation:** [specification](docs/spec.md), [decisions](docs/adr/), [glossary](GLOSSARY.md) and [rules for agents](AGENTS.md).

### 🤝 Contributing

Issues and pull requests are welcome, in English. Read the specification and the decisions first: they explain why things are the way they are. `main` is protected, so work on a branch and open a pull request.

## 🧭 Related plugins

- 🔎 [**Inset**](https://github.com/GSilvestri92/cartographer-inset) shows the part of the graph around the concepts you choose.
- 📝 [**Marginalia**](https://github.com/GSilvestri92/cartographer-marginalia) brings what you decide in a review back to the KB.

Almanac does not depend on either.

## 📄 License

[MIT](LICENSE). The skills in `.claude/skills/` come from [mattpocock/skills](https://github.com/mattpocock/skills) and keep that repository's [MIT license](.claude/skills/LICENSE).
