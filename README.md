![NEST84 — Open Source Workshop](https://github.com/SaschaSch1984/SaschaSch1984/raw/main/nest84-banner.svg)

# FALKENWACHT — Das Zeitalter der schwarzen Rosen

**Playable development version 6.0 · Godot 4.8 Standard · offline campaign**

An original fantasy defense and empire-building project from the NEST84 workshop, developed with ChatGPT assistance. Build defenses, manage your kingdom, defend the city and help Theo in the legendary quest for the stolen liver sausage.

## Features
- 1,000 campaign waves, endless mode, sandbox and tactical battles.
- Empire management, city districts, alliances, supplies, training and upgrade systems.
- Offline single-player gameplay; optional LAN and WebDAV transfer features.
- **Rosentor**, a separate companion Godot project based on Heimweg, with a portal pass system.

## Run from source
1. Install **Godot 4.8 Standard** from https://godotengine.org/.
2. Open `Falkenwacht-6.0/project.godot`.
3. Import resources and press F5.
4. For the companion adventure, open `Rosentor/project.godot` separately.

The included export presets support desktop builds and further targets; install official export templates for the matching Godot version. This source package does not include website production configuration, player data, signing keys or Android binaries. Offline play needs no network. Do not expose the optional LAN service directly to the internet.

## Hardware / software
- Windows x64 or Linux x86_64 and a compatible graphics driver (GL Compatibility renderer).
- Keyboard and mouse; the game also includes mobile-oriented interface support.
- Actual minimum hardware, performance and Android compatibility still need measurement.

## Technical checks
Both Godot 4.8 projects imported successfully in headless mode. The battle (214), empire (290) and Rosentor portal (24) regression suites passed: **528 checks, 0 failures**. See TESTING.md. These tests are not a full multiplayer, graphical or platform certification.

## Project structure
- `Falkenwacht-6.0/` – main game, assets, audio, scripts and export presets.
- `Rosentor/` – independent companion story project.
- `Tests/` – regression scripts and their original instructions.

## License and credits
Original project code and project-created assets are offered under the MIT license to the extent the maintainer has rights to them. Bundled third-party components keep their own license notices; see THIRD_PARTY_NOTICES.md.

[More NEST84 projects](https://nest84.de)

## Development tracking

See [ROADMAP.md](ROADMAP.md) for milestones and [GitHub Actions](https://github.com/SaschaSch1984/nest84-falkenwacht/actions) for automated checks. On a published tagged release, the separate desktop workflow attempts to build unsigned Windows and Linux ZIPs from that tag, with SHA-256 checksums. Check the release assets and workflow status before downloading.
