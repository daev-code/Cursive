# Cursive for WoW Forever

Shows your curses and other debuffs on several enemies at once. For the WoW Forever client (Interface 16001). Not tested on Blizzard's servers.

Not related to the separate project named Cursive Forever.

## Where it comes from

| | |
|---|---|
| Based on | https://octowow.st/git/Microchip/Cursive |
| Started from | commit [`5b73c73c23`](https://octowow.st/git/Microchip/Cursive/commit/5b73c73c236194136f8192bf57d932a70197fa51), version 1.6.1-forever-alpha1 |
| Authors | Pepopo, Wayoff333 and OEVG, Forever version published by Microchip |
| Licence | MIT, see `LICENSE` |

This isn't the authors' version but, at least for now, a quick fix of it. The authors aren't responsible for our
changes. To contribute, please go to the original: see [CONTRIBUTING.md](CONTRIBUTING.md).

## What we changed

- Lists nearby enemies as the 1.12 version did: the target always, and only those in combat while you're fighting yourself.
- The "no visible enemies" text only shows while the window can be moved.

More in [CHANGELOG.md](CHANGELOG.md). [Every changed line](https://github.com/daev-code/Cursive/compare/9507709845...main).

## Install

`git clone https://github.com/daev-code/Cursive.git` in `Interface\AddOns`, or give that link to a tool that installs addons
from git. If you download the zip instead, rename the folder in it to `Cursive`: the game needs that exact name.

It replaces the original version: both use the same folder and settings.

## Tests

Offline, against a simulated game. They need Python with `lupa` and nothing else.

    python -I tests/all.py
