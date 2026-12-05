# Changelog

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
