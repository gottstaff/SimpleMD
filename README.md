<p align="center">
  <img src="icons/sc-apps-io.github.gottstaff.SimpleMD.svg" alt="SimpleMD icon" width="128" height="128">
</p>

<h1 align="center">SimpleMD</h1>

<p align="center">A minimal KDE markdown editor with live preview.</p>

<p align="center">Work in progress. This is a personal tool designed for a low-distraction, neurodivergent workflow that encourages hyperfocus. <strong>SimpleMD is not designed with broad accessibility in mind.</strong></p>

## About

SimpleMD is spartan: a split editor, a live preview, and little else. No plugin system, no cloud sync, no bloated toolbar. Just markdown rendered well in a focused full-screen window and a minimal AI assistant because I'm fed up with writing formulae in LaTeX.

On Manjaro / Arch, use the install script below. On other Linux systems with Flatpak, see the Flatpak section.

![SimpleMD split editor with live preview](docs/screenshot.png)

## Features

- **Split-pane editing.** Markdown on the left, live preview on the right.
- **Single pane mode.** Markdown comfortably centered when expression matters.
- **Rich preview.** Math (KaTeX), chemistry (mhchem), Mermaid diagrams, …
- **Visual equation editor.** MathLive WYSIWYG dialog with symbol keyboard.
- **Document outline.** Jump between headings in long documents.
- **Insert menus.** Snippets for common markdown, math, basic chemistry, citations, …
- **Images.** Insert or paste; on save, optionally copy into an `images/` folder beside the document.
- **PDF export.** Print or save from the preview with basic formatting options.
- **Light AI editing.** One optional command for quick rewrites and insertions (see below).
- **KDE-native.** Kirigami UI, desktop theming, full-screen focus mode.

## AI-assisted light editing

One dialog, direct apply. No chat panel, presets, streaming, or diff review.

Rewrite a paragraph, translate a sentence, insert an equation or a chemical compound in LaTeX, create tables, …

![AI edit demo](docs/ai-demo.gif)

Any **OpenAI-compatible** `/chat/completions` endpoint works:

| Setup | API base URL | API key |
| --- | --- | --- |
| Cloud (OpenAI, DeepSeek, …) | Provider URL | Your API key |
| Local (Ollama, llama.cpp, LM Studio, …) | e.g. `http://127.0.0.1:11434/v1` | Whatever the server expects (often any placeholder) |

Configure **API base URL**, **Model**, and related options in **Settings → Preferences…** (AI section).

**Privacy:** each request sends your instruction plus either the current selection or ~1,200 characters of context around the cursor or the selected text to the configured server. **With an external provider, that content leaves your machine**.

**Security:** the API key is stored in the system keyring (KWallet or Secret Service) when available. If no keyring is accessible, the key is kept in memory for the current session only.

AI is optional. Without it, the editor runs normally.

## Install

### Manjaro / Arch

Clone the repository, then run the install script from the repository root:

```bash
git clone https://github.com/gottstaff/SimpleMD.git
cd SimpleMD
./scripts/install-manjaro.sh
```

The script installs dependencies, builds a local package, and installs it with `pacman`. Do not run it as root. Launch with `simplemd` or from the application menu (Utility / Text Editor).

### Flatpak

```bash
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak remote-add --user --if-not-exists --no-gpg-verify simplemd \
  https://gottstaff.github.io/SimpleMD/simplemd.flatpakrepo
flatpak install --user simplemd io.github.gottstaff.SimpleMD
```

Launch from the application menu or with `flatpak run io.github.gottstaff.SimpleMD`.

## Update

### Manjaro / Arch

Pull the latest changes in your local checkout, then run the install script again:

```bash
git pull
./scripts/install-manjaro.sh
```

### Flatpak

Update the app (and related runtimes from Flathub) with:

```bash
flatpak update --user io.github.gottstaff.SimpleMD
```

If you installed it system-wide instead of with `--user`, omit `--user`.

## Uninstall

### Manjaro / Arch

Remove SimpleMD and dependencies that no other installed package needs:

```bash
sudo pacman -Rns simplemd
```

### Flatpak

Uninstall the app:

```bash
flatpak uninstall --user io.github.gottstaff.SimpleMD
```

Remove everything (app, repository, sandbox settings, …):

```bash
flatpak uninstall --user io.github.gottstaff.SimpleMD
flatpak remote-delete --user simplemd
flatpak uninstall --user --unused
rm -rf ~/.var/app/io.github.gottstaff.SimpleMD
```

Check the list before confirming `--unused`; it may remove KDE/Qt runtimes other Flatpak apps still need.

## Third-party licenses

See [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md) for bundled vendor assets and Mermaid-related third-party licensing details.

## License

SimpleMD is licensed under **GPL-3.0-or-later**. See `LICENSE`.
