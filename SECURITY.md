# Security

## Report a vulnerability

Please report a security problem privately: on the repository page, open the **Security**
tab and choose **Report a vulnerability**. Do not open a public issue for it.

Only the latest version receives fixes.

## What Doorbell does on your Mac

Doorbell is three shell scripts.

**`notify.sh`** is the one Claude Code runs as a hook. It:

- reads the event that Claude Code hands it, the list of open windows that VS Code keeps
  in `~/Library/Application Support/Code/User/globalStorage/storage.json`, the
  `.code-workspace` files in the project folder and its parent folder, about the last
  8 MB of the chat's transcript, the file that the event names, from which it takes only
  the chat's name, and Claude Code's settings file, `~/.claude/settings.json`, from which
  it takes only its own Silent mode switch. For a chat in T3 Code it also reads the id that
  T3 Code gave your Mac, from `~/.t3/userdata/environment-id`;
- plays a system sound with `afplay`, shows a banner with terminal-notifier (or with
  `osascript` when terminal-notifier is missing or refused) and, with the `speak` option
  on, speaks with `say`. A click on the banner runs `/usr/bin/open` on a VS Code folder or
  workspace and on the extension's link to the chat, or on T3 Code's link to the chat;
- writes a log and a few small state files to
  `~/.claude/plugins/data/doorbell-slavic-sensei/`, trims the log, and deletes its own
  state files once they have not changed for three days, as well as the file `silent` that
  version 0.3.0 left there. While silent mode is on, it also keeps there the list of the
  chats in the silent-mode banner, with their names and, for chats in T3 Code, their links.

**`doctor.sh`** runs only through the doctor skill: when you type `/doorbell:doctor`, or
when you ask Claude to check or test Doorbell. It reads the settings of terminal-notifier,
looks through the list that `launchctl list` prints for a stuck record of terminal-notifier,
checks that VS Code's window list or, in T3 Code, the id of your Mac is there, and sends one
test alert through `notify.sh`. It does not remove a stuck record: it shows the command that
does. If macOS has never been asked whether terminal-notifier may show notifications, it
also registers the terminal-notifier app with macOS and opens it once, so that macOS shows
its permission dialog.

**`silent.sh`** runs only when you type `/doorbell:silent`, and through `doctor.sh`, which
asks it whether silent mode is on. It sets Doorbell's Silent mode switch with Claude Code's
own command, `claude plugin configure`, as the options form does, and reads the switch back
from the settings file. It deletes the file `silent` that version 0.3.0 left in the same
folder. When silent mode goes off, it deletes the list of the silent-mode banner, removes
that banner, and tells Claude, in that chat, the names of the chats that were still in it.
Claude cannot run the command by itself: the skill is for manual use only, and the
permission it carries covers this one script.

None of the scripts makes a network request. The only permission they need is the macOS consent
to show notifications: for terminal-notifier, or for Script Editor when Doorbell falls back
to AppleScript.

## Untrusted input

Part of what the scripts read comes from the project you have open: its directory name,
the names and contents of `.code-workspace` files, the chat's name, and text written by the
model or by an MCP server. The scripts treat all of it as data:

- **The click command** of a banner is built only from a quoted path and from the session
  id, which is used only when it has the shape of a session id. For a chat in T3 Code it is
  built only from the two ids in the link, percent-encoded and quoted. A directory or file
  name cannot add a command to it.
- **A click asks VS Code only for what it already had open** when the alert was sent. A
  workspace file that sits in a repository is never opened just because it is there. T3 Code
  is asked only for the chat that rang.
- **The log** holds the names of events, tools, MCP servers and projects, with control
  characters removed. It holds no message text, no commands and no chat names.
- **A banner** never shows the shell command of a permission prompt, only the tool name and
  its description or file name.
- **The chat's name** goes only into the banner's title and, while silent mode is on, into
  the list of the silent-mode banner, with control characters removed and cut to 60
  characters. Only a line that starts as a title line counts, so a name quoted in a message
  cannot pass for the chat's.
- **What you type after `/doorbell:silent`** reaches the script in single quotes, and only
  `on`, `off` and `status` do anything. Any other word changes nothing.

The tests in [tests/run.sh](tests/run.sh) cover each of these points.
