# Validation · Falkenwacht 6.0 and Rosentor

Validated in Godot 4.8 stable Standard headless mode with isolated Linux test saves.

| Suite | Checks | Failures |
| --- | ---: | ---: |
| qa_battle6.gd | 214 | 0 |
| qa_empire.gd | 290 | 0 |
| rosentor.gd | 24 | 0 |
| Total | 528 | 0 |

All suites and both imports returned exit code 0. From the repository root, on Linux:
```bash
XDG_DATA_HOME="$(mktemp -d /tmp/qa-falkenwacht.XXXXXX)" godot --headless --path Falkenwacht-6.0 --import
XDG_DATA_HOME="$(mktemp -d /tmp/qa-battle.XXXXXX)" godot --headless --path Falkenwacht-6.0 --script "$PWD/Tests/qa_battle6.gd"
XDG_DATA_HOME="$(mktemp -d /tmp/qa-empire.XXXXXX)" godot --headless --path Falkenwacht-6.0 --script "$PWD/Tests/qa_empire.gd"
XDG_DATA_HOME="$(mktemp -d /tmp/qa-rosentor-import.XXXXXX)" godot --headless --path Rosentor --import
XDG_DATA_HOME="$(mktemp -d /tmp/qa-rosentor.XXXXXX)" godot --headless --path Rosentor --script "$PWD/Tests/rosentor.gd"
```
Keep each data directory separate because fixtures create saves. More tests are included in Tests/. Network integration, manual visuals, audio and actual Android/Windows performance were not certified.
