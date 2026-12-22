<div align="center">

# Doorbell for Claude Code

**Claude Code rings when it needs you.**

Doorbell plays a sound and shows a clickable macOS banner when Claude Code in VS Code or
T3 Code needs your approval, asks a question or finishes a turn.<br>
One click takes you to the right window and the right chat.

[![CI](https://github.com/Slavic-Sensei/claude-code-doorbell/actions/workflows/ci.yml/badge.svg)](https://github.com/Slavic-Sensei/claude-code-doorbell/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Platform: macOS](https://img.shields.io/badge/platform-macOS-lightgrey.svg)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/hero-dark.svg">
  <img src="docs/assets/hero-light.svg" width="860" alt="Diagram: three VS Code windows run Claude Code. The one that needs approval sends a sound and a macOS banner, and a click on the banner leads back to that window and that chat.">
</picture>

An independent community project, not affiliated with or endorsed by Anthropic.

</div>

## Why Doorbell

Claude Code works for minutes at a stretch, so you look away: at another window, another
chat, your inbox. Then it stops and waits for you. It needs permission, has a question or
has finished. The only sign is a small dot on a tab you are not looking at. With a few
windows open, a chat can sit idle for a long time before you notice.

Doorbell gives every window a bell.

## What you get

Doorbell rings in four situations. A turn is one answer from Claude to one of your prompts.

| When Claude… | You hear | The banner says |
| --- | --- | --- |
| needs your approval to use a tool | Funk | **Needs your approval**, with the tool and what it is for |
| has a question or a plan for you | Funk | **Has a question for you** with the question, or **Plan ready for review** |
| finishes a turn that took 10 seconds or longer | Glass | **Finished — waiting for you**, with the first words of the reply |
| is stopped by an API error, such as a rate limit | Basso | **Stopped by an error**, with the error |

Every banner is titled with the project and the chat, for example **web · Fix the login**,
so you know which window and which chat is calling without opening either. The chat's name
is the one you gave it or, if you gave none, the one Claude Code generated. A chat without a
name yet shows **Claude · web**.

- **A click takes you there.** The VS Code window of that project comes forward and shows
  that chat. If the chat runs in [T3 Code](https://github.com/pingdotgg/t3code), T3 Code
  comes forward and shows it.
- **One ring per prompt.** Claude Code can raise up to three events for a single prompt.
  Doorbell rings once.
- **A pause is not the end.** When a turn ends while agents or workflows it started are
  still running, you get a banner without a sound. The bell rings when the work is really
  done.
- **Quiet after a quick answer.** A turn shorter than 10 seconds ends without a sound or a
  banner. Doorbell goes by the clock alone: it cannot see whether you are looking at the
  chat. A prompt that needs you always rings.
- **Quiet for scripts.** Doorbell stays silent for `claude -p`, SDK scripts and cron jobs,
  because nobody is waiting at a window.
- **Silent mode when you want quiet.** Switch it on in Doorbell's options, or type
  `/doorbell:silent`, and only prompts that need you ring. Finished turns stay quiet, and
  turns that end with an error or a pause share one banner without a sound.
  [Silent mode](#silent-mode) has the details.
- **Heard in Focus.** A Focus mode hides the banner, but not the sound. For fewer rings use
  silent mode, and for none at all the `mute` option.
- **Out of the way.** Claude Code does not wait for Doorbell. Its hooks run in the
  background, return nothing and always exit with code 0.
- **Private.** Everything stays on your Mac. No network requests, no telemetry.

## Quick start

You need a Mac, VS Code with the Claude Code extension or T3 Code, and `jq`. Run
`jq --version` to check; if the command is not found, run `brew install jq`.
[Requirements](#requirements) has the details.

**1. Install terminal-notifier** with [Homebrew](https://brew.sh). It is what makes a
banner clickable. Without it you still get the sound and a plain banner.

```bash
brew install terminal-notifier
```

**2. Install the plugin.** In a Claude Code chat in VS Code, type `/plugins`. On the
**Marketplaces** tab, enter `Slavic-Sensei/claude-code-doorbell` to add it as a source.
Then, on the **Plugins** tab, click **Install** next to Doorbell and choose
**Install for you**. A form with the options follows; the defaults are fine.

If you have the `claude` command-line tool, two commands do the same:

```bash
claude plugin marketplace add Slavic-Sensei/claude-code-doorbell
claude plugin install doorbell@slavic-sensei
```

Either way, Doorbell then rings for chats in VS Code and in T3 Code.

A chat that was open before the install loads the plugin when you type `/reload-plugins`
in it.

**3. Run the check.** In a Claude Code chat, type:

```text
/doorbell:doctor
```

Claude runs a short script that checks the setup and sends a test alert. It may ask you to
approve the command first, and that prompt is your first ring. The first time, macOS also
asks whether terminal-notifier may show notifications: choose **Allow** and run the check
once more. Then open System Settings → Notifications → terminal-notifier and set the alert
style to **Persistent**, so a banner stays on screen until you click it.

That is all. Ask Claude for something that takes 10 seconds or longer, switch to another
window and wait for the bell. The [guide](docs/GUIDE.md) walks through every step and shows
what you should see.

## Options

| Option | Default | Meaning |
| --- | --- | --- |
| `language` | `en` | Language of the banner text: `en` or `cs`. |
| `min_done_seconds` | `10` | Turns shorter than this many seconds are not announced. Counted from your prompt until Claude stops. `0` announces every turn. |
| `sound_attention` | `Funk` | Sound when Claude needs you. A name from `/System/Library/Sounds`. |
| `sound_done` | `Glass` | Sound when Claude has finished. |
| `sound_error` | `Basso` | Sound when a turn was stopped by an error. |
| `speak` | `false` | After the sound, a voice says which project is calling. |
| `voice` | system voice | A voice from `say -v '?'`. |
| `silent` | `false` | [Silent mode](#silent-mode): only prompts that need you ring. A change applies to every open chat at once. |
| `mute` | `false` | No sound and no banner. Events are still logged. |

The form shows a text field empty until you set it. An empty field means the default from
this table.

To change them, type `/plugins` and click the gear icon on Doorbell's row. With the
`claude` command-line tool, repeat the install command with the option:

```bash
claude plugin install doorbell@slavic-sensei --config language=cs
```

## Silent mode

For a stretch of work in which you want to hear only what stops Claude, switch on
**Silent mode** in Doorbell's options: type `/plugins` and click the gear icon on Doorbell's
row. Or type this in any Claude Code chat:

```text
/doorbell:silent
```

Then only prompts that keep Claude waiting for you ring: approvals, questions, plans and
requests from MCP servers. A finished turn stays quiet, without a sound or a banner. A turn
that ends with an error, or pauses while background work goes on, is listed in one banner
titled **Silent mode**, which makes no sound. It names the chats, errors first, and a click
opens the first one. A chat leaves it when one of its turns ends normally.

The switch and the command are two ways to the same thing. Silent mode applies to every chat
at once and stays on, also after a restart, until you switch it off in the options or type
`/doorbell:silent off`. The command's reply then names the chats that were still in the
banner. `/doorbell:silent status` tells you whether silent mode is on. Only you turn it on or
off: Claude cannot do it by itself. The [guide](docs/GUIDE.md#silent-mode) has the details.

## How a click finds the window and the chat

VS Code brings an existing window forward only when it is asked to open exactly what that
window holds. So Doorbell looks up the project in the list of open windows that VS Code
keeps, and asks VS Code for that folder or workspace. One second later it opens the
extension's own link to the chat, which shows it whether it lives in an editor tab or in
the side bar.

Doorbell does not guess a window. If the project is not in VS Code's list, a click only
brings VS Code forward.

T3 Code needs one step: it has a link for each of its threads, `t3code://threads/…`, and
comes forward by itself when Doorbell opens it.

The [guide](docs/GUIDE.md#how-a-click-works) has the details.

## Requirements

- **macOS.** Tested on macOS 27 on Apple Silicon. Intel Macs and earlier versions of
  macOS are untested.
- **VS Code with the Claude Code extension.** Tested with VS Code 1.140 and extension
  version 2.1.292. Older versions of either are untested.
- **Or T3 Code for macOS.** Tested with T3 Code (Beta) 0.1.17. Older versions are
  untested.
- **`jq`.** Recent versions of macOS include it. Check with `jq --version`; if it is
  missing, run `brew install jq`.
- **[terminal-notifier](https://github.com/julienXX/terminal-notifier) 3 (recommended).**
  Without it you still get the sound and a banner, but a click on the banner cannot open
  the chat. Homebrew offers a prebuilt package for Apple Silicon only. On an Intel Mac,
  Homebrew builds terminal-notifier from source, which needs Xcode.

## Limitations

- **macOS only.** Linux and Windows are not yet supported (WIP).
- **Clicking a banner works only with T3 Code and with Visual Studio Code itself,** there
  with the project open in one of its windows. Cursor, VS Code Insiders and other forks are
  untested, as is Claude Code in a plain terminal. Expect the sound and a plain banner
  there.
- **In a workspace with several folders,** a click finds the window when the chat runs in
  the workspace's first folder, which is where the extension starts it.
- **The link to a T3 Code chat may change.** T3 Code is a beta, and Doorbell uses a link
  that its code supports but its documentation does not describe. If an update changes it,
  Doorbell still rings, but a click may no longer reach the chat.
- **Remote sessions do not ring.** With SSH, WSL or a Dev Container the hooks run on the
  remote machine, not on your Mac.
- **Doorbell does not know what you are looking at.** It rings even when the chat that
  calls is in front of you. Only turns shorter than `min_done_seconds` end quietly, and in
  silent mode every finished turn.
- **Without terminal-notifier** the banner is sent through AppleScript. A click on it does
  not take you to the chat, and macOS shows it only if Script Editor is allowed to send
  notifications. Silent mode then shows no banner for errors and pauses, because such a
  banner could not be replaced and they would pile up.
- **Two alerts are tested with made-up events only:** the one for an API error and the one
  for an MCP server asking for input. Neither has come up in daily use yet.

## Privacy and security

Doorbell is about 850 lines of shell in three scripts, short enough to read before you
install: [notify.sh](plugins/doorbell/scripts/notify.sh), which Claude Code runs as a hook,
[doctor.sh](plugins/doorbell/scripts/doctor.sh), the setup check, and
[silent.sh](plugins/doorbell/scripts/silent.sh), which turns silent mode on and off.

- **Nothing leaves your Mac.** There are no network requests.
- **A banner shows** the project and the chat's name in its title, and up to 140
  characters below it: the start of Claude's reply, the question, the error, or the
  message of an MCP server or of Claude Code itself. For a permission prompt it shows the
  tool with its description or file name, never the command. Whether banners appear on the
  lock screen is your macOS setting: System Settings → Notifications → Show previews.
- **For the chat's name, Doorbell reads the end of the chat's transcript,** the file in
  which Claude Code keeps the conversation, about its last 8 MB. It takes only the lines
  that hold the name.
- **To know whether silent mode is on,** Doorbell reads one value from Claude Code's
  settings file, `~/.claude/settings.json`: its own Silent mode switch.
- **The log records** the time, the first characters of the session id, the event, the
  tool or MCP server (or the kind of notification or error), the project name, where
  Claude Code runs and what Doorbell did. It holds no message text, no commands and no chat
  names.
- **While silent mode is on,** a file in Doorbell's data folder lists the chats in the
  silent-mode banner, with their names. Turning silent mode off deletes it.
- **A click asks VS Code only for** a folder or workspace that was open in VS Code when
  the alert was sent, and for the chat that rang. It asks T3 Code only for the chat that
  rang.
- **To build the link to a T3 Code chat,** Doorbell reads the id that T3 Code gave your Mac
  from `~/.t3/userdata/environment-id`.

[SECURITY.md](SECURITY.md) says what the scripts read, write and run, and how to report a
vulnerability.

## Troubleshooting

Start with `/doorbell:doctor`. It names what is wrong and how to fix it.

| Symptom | Likely cause and fix |
| --- | --- |
| Nothing at all, not even a sound | The chat has not loaded the plugin: type `/reload-plugins`. Or `jq` is missing: check `jq --version`. |
| Sound, but no banner | A Focus mode is on, or notifications are off for terminal-notifier. Check System Settings → Notifications. |
| The banner disappears too fast | Its alert style is Temporary. Set it to Persistent in System Settings → Notifications → terminal-notifier. |
| Banners of several chats pile up | In System Settings → Notifications → terminal-notifier, set Notification grouping to **By Application**. macOS then keeps them in one stack. |
| The title shows **Claude · project**, not the chat's name | The chat has no name yet. Claude Code names a new chat soon after your first prompt, or you name it yourself with `/rename`. |
| A click does nothing or only shows VS Code | terminal-notifier is missing, or Doorbell could not tell which window holds the project. Run `/doorbell:doctor`. |
| A click shows T3 Code, but not the chat | Doorbell could not tell which chat it was. Run `/doorbell:doctor` in that chat. |
| A click does nothing at all, though the log says `click: chat` | macOS refused to start terminal-notifier for the click. Run `/doorbell:doctor`: it names the stuck record and the command that removes it. The [guide](docs/GUIDE.md#a-click-does-nothing) has the details. |
| No ring after a short answer | Turns shorter than `min_done_seconds` stay silent on purpose. Lower it, or set it to `0` to hear every turn. |
| Approvals ring, but finished turns do not | Silent mode is on. `/doorbell:silent status` tells you. Switch it off in Doorbell's options, or type `/doorbell:silent off`. |
| It rings while you are looking at the chat | Doorbell cannot tell where you are looking. It skips only turns shorter than `min_done_seconds`, so raise that number for fewer rings, or turn on [silent mode](#silent-mode). The time limit never silences approvals, questions or errors. |

Every alert, and every decision not to alert, is written to
`~/.claude/plugins/data/doorbell-slavic-sensei/doorbell.log` with the reason. The
[guide](docs/GUIDE.md#troubleshooting) explains how to read it.

## Uninstall

```bash
claude plugin uninstall doorbell@slavic-sensei
claude plugin marketplace remove slavic-sensei
```

Or use the trash icons in `/plugins`. terminal-notifier stays installed; remove it with
`brew uninstall terminal-notifier` if nothing else uses it.

## Contributing

Bug reports, fixes and translations are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) says
how to run the tests and what is in scope.

## License

[MIT](LICENSE). Claude and Claude Code are trademarks of Anthropic.
