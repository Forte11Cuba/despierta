# *Despierta*: learn Bitcoin by playing

[Español](README.es.md) · **English**

*Despierta* ("Wake up") is a Bitcoin course turned into a story game, played on your phone. Something is wrong with the system: the ATM has no cash, the bank app is down, and your salary melts away month after month. Little by little you wake up and discover Bitcoin.

The game is in Spanish and set in a fictional Cuban neighborhood.

- **Works offline.** It installs as an app (APK) that can be shared via Zapya, Telegram or USB, and the whole course can be completed without a connection.
- **Fake money, real flows.** You practice with wallets, Lightning, Cashu and Mostro inside the game, following the same steps as the real apps. With a connection or at a workshop, you can use the Simulator (a regtest network) and real apps such as LNbits, LaChispa or Mostro. Nobody risks real money.
- **Minigames and challenges** of increasing difficulty, such as finding payment routes on Lightning or resolving a dispute in a P2P market.
- **Built with Flutter** (APK and web version). A Rust backend for the real Simulator Mode will come later; today the whole game works without it.

## Documents (in Spanish)

- **Curriculum:** [docs/curriculum.md](docs/curriculum.md). What you learn in each chapter.
- **Game design notes:** [docs/game-design.md](docs/game-design.md). Story, style and mechanics.
- **Architecture and technology:** [docs/architecture.md](docs/architecture.md). Technical decisions, infrastructure, costs and risks.

## Repository structure

| Folder | Contents |
|---|---|
| `docs/` | Product documentation |
| `specs/` | Chapter and feature specifications |
| `content/` | Game content: YAML scripts, questions and manuals. Tone rules are in `content/canon/tone.md` and the script format in `content/schema/script.md` |
| `app/` | The game: Flutter app (Android, Linux and web) |
| `tools/` | Content validators and compilers |

## Contributing content

Before proposing changes to `content/` or `app/lib/phone/ui_strings.dart`, run the validator and its tests (requires Python 3 and PyYAML):

```bash
pip install pyyaml
tools/lint-content
tools/tests/run
```

## License

- **Code** (`app/`, `tools/`): [MIT](LICENSE).
- **Content** (`content/`, `docs/`, `specs/` and images): [CC BY-SA 4.0](content/LICENSE). You may translate and adapt it if you credit the source and share under the same license.
- The **Cuba Bitcoin** name and logo are not covered by these licenses: a modified version may not present itself as the official one.

## Community

- **Website:** https://cubabitcoin.org
- **Telegram:** https://t.me/Cuba_Bitcoin

> Draft. The curriculum is being prepared from the 3rd edition (January 2027).
