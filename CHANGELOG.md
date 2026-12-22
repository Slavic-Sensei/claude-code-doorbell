# Changelog

## 0.3.4 — 2026-12-22

### Added

- A click on a banner from a chat in T3 Code opens T3 Code and that chat. Until now such a
  banner rang but led nowhere. When Doorbell cannot tell which chat it was, a click brings
  T3 Code forward.
- `/doorbell:doctor`, run in T3 Code, says whether a click can open the chat.

### Changed

- The silent-mode banner remembers for each chat whether it runs in VS Code or in T3 Code, so
  a click opens the first chat in the right app.

## 0.3.3 — 2026-12-16

### Added

- `/doorbell:doctor` finds a stuck record of terminal-notifier in macOS. While it is there,
  banners still appear and ring, but a click on one does nothing. The check names the
  command that removes the record; it does not remove it itself.

## 0.3.2 — 2026-12-08

### Fixed

- Silent mode switched off in Doorbell's options could stay on. A mark that
  `/doorbell:silent` of version 0.3.0 had left still counted, and the options form can
  neither show nor remove it. Now the switch alone decides, so the form always shows whether
  silent mode is on, and the mark is deleted.

### Changed

- Where the `claude` command is missing, `/doorbell:silent` and `/doorbell:silent off`
  change nothing and point you to the switch in Doorbell's options. They no longer leave a
  mark of their own.

## 0.3.1 — 2026-12-06

### Added

- Silent mode has a switch in Doorbell's options, next to Mute. A change applies to every
  open chat at once: Doorbell reads the switch from Claude Code's settings file each time a
  chat would ring, not only when the chat loads the plugin.

### Changed

- `/doorbell:silent` and `/doorbell:silent off` set that same switch, so either way turns
  silent mode on or off. Where the `claude` command is missing, they keep using a mark in
  Doorbell's data folder, as 0.3.0 did, and a mark left by 0.3.0 still counts.
- Switched off in the options, silent mode removes its banner at the next event of any chat.
- `/doorbell:silent status` and `/doorbell:doctor` say what holds silent mode on, and no
  longer since when.

## 0.3.0 — 2026-12-05

### Added

- Silent mode, for when you want to hear only what stops Claude. Type `/doorbell:silent` in
  any chat: approvals, questions, plans and requests from MCP servers ring as always, and
  finished turns stay quiet. Turns that end with an error, or pause while background work
  goes on, are listed in one banner without a sound, and a click on it opens the first chat
  in the list. Silent mode applies to every chat at once until you type
  `/doorbell:silent off`, and `/doorbell:silent status` tells you whether it is on.
- `/doorbell:doctor` says when silent mode is on. Its test alert rings anyway.
- The log marks what silent mode held back with `silent:`.

## 0.2.0 — 2026-10-20

### Added

- The banner's title names the chat as well as the project, for example
  **web · Fix the login**, so you can tell the chats of one project apart. The name is the
  one you gave the chat or, if you gave none, the one Claude Code generated. A chat without
  a name yet keeps the title **Claude · web**.
- The log says whether a banner named its chat, `name: yes` or `name: no`. The name itself
  is never logged.

## 0.1.1 — 2026-10-08

### Changed

- The options form says what the time limit measures and what an empty field means.
- The log gives the length of a finished turn and the limit in use.

## 0.1.0 — 2026-10-08

First release.

### Added

- A sound and a macOS banner when a Claude Code session in VS Code needs approval, asks a
  question, presents a plan, finishes a turn, or is stopped by an API error.
- A click on the banner that brings the VS Code window of the project forward and opens
  the chat of the session.
- One ring per prompt, a silent banner for a turn that ends with background work still
  running, and silence for turns shorter than 10 seconds and for headless runs.
- Options for the banner language (`en`, `cs`), the three sounds, a spoken project name,
  the time limit for short turns, and mute.
- A setup check, `/doorbell:doctor`, that sends a test alert.
