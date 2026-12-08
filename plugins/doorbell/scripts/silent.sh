#!/bin/bash
#
# Purpose: Turn Doorbell's silent mode on or off, or tell whether it is on. In silent mode only
#          prompts that need the user ring: finished turns stay quiet, and turns that end with
#          an error or pause are listed in one banner without a sound (see notify.sh).
#          The switch is the option Silent mode, which this script sets the way the options
#          form does, so that the form always shows whether silent mode is on.
# Inputs:  $1 the plugin's data directory, as the skill /doorbell:silent fills it in.
#          $2 what the user typed after the command: nothing or on, off, or status.
#          DOORBELL_CLAUDE, for the tests: the claude command to use.
# Outputs: A few sentences on stdout, for Claude to pass on. Exit code always 0: any other code
#          would abort the skill, and the user would see an error instead of the answer.

# claude and terminal-notifier may live where the editor's PATH does not look.
PATH="$PATH:$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin"
exec 2>/dev/null

data_dir="${1:-}"
wanted=$(printf '%s' "${2:-}" | tr -d '[:space:]' | tr '[:upper:]' '[:lower:]')

# Claude Code fills in the folder. Anything but an absolute path means it did not, and then
# the plugin's id, and with it the switch, is not known either.
case "$data_dir" in
  /*) ;;
  *) echo "Doorbell could not tell where its data folder is, so nothing changed."; exit 0 ;;
esac
summary="$data_dir/silent.summary"
settings="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json"
id="doorbell@$(basename "$data_dir" | sed 's/^doorbell-//')"   # doorbell-slavic-sensei: doorbell@slavic-sensei
claude_cmd="${DOORBELL_CLAUDE:-$(command -v claude)}"

# Version 0.3.0 turned silent mode on with a mark in the data folder. It no longer counts.
rm -f "$data_dir/silent"

# The switch as the settings file holds it: true, false, or nothing when it was never set.
switch() {
  jq -r --arg id "$id" '.pluginConfigs[$id].options.silent | if . == null then empty else tostring end' "$settings"
}
# Sets the switch through Claude Code's own command, and checks that it took.
set_switch() {
  [ -n "$claude_cmd" ] && [ -x "$claude_cmd" ] || return 1
  printf '{"silent":"%s"}' "$1" | "$claude_cmd" plugin configure "$id" --values-stdin >/dev/null || return 1
  [ "$(switch)" = "$1" ]
}
is_silent() { [ "$(switch)" = "true" ]; }

# The chats in the silent-mode banner, in one line: "web · Fix the login (error), docs (paused)".
listed() { awk -F'\t' 'NF { printf "%s%s (%s)", (n++ ? ", " : ""), $4, $1 }' "$summary"; }

# The banner and its list belong to one stretch of silent mode.
clear_summary() {
  rm -f "$summary"
  if command -v terminal-notifier >/dev/null; then terminal-notifier -remove doorbell-silent >/dev/null; fi
}

explain() {
  echo "Only prompts that need you ring: approvals, questions, plans and requests from MCP servers. Finished turns stay quiet, and turns that end with an error or pause are listed in one banner without a sound. This holds in every chat until you type /doorbell:silent off or turn off Silent mode in Doorbell's options."
}
# Without Claude Code's command the switch cannot be set from here, but the form can set it.
use_the_form() {
  echo "Doorbell could not $1 its switch, because the claude command is missing or failed, so nothing changed. Turn Silent mode $2 in Doorbell's options instead: type /plugins and click the gear icon on Doorbell's row, or use /config."
}

case "$wanted" in
  ""|on)
    if is_silent; then
      echo "Silent mode was already on, so nothing changed."; explain
    elif set_switch true; then
      clear_summary
      echo "Silent mode is on: its switch in Doorbell's options is on now."; explain
    else
      use_the_form "turn on" on
    fi ;;
  off)
    if ! is_silent; then
      echo "Silent mode was already off."
    elif set_switch false; then
      echo "Silent mode is off: every alert rings again."
    else
      use_the_form "turn off" off; exit 0
    fi
    names=$(listed)
    [ -n "$names" ] && echo "Still in the silent-mode banner: $names."
    clear_summary ;;
  status)
    if is_silent; then
      echo "Silent mode is on: its switch in Doorbell's options is on."; explain
      names=$(listed)
      if [ -n "$names" ]; then echo "In the silent-mode banner: $names."; else echo "The silent-mode banner is empty."; fi
    else
      echo "Silent mode is off: every alert rings."
    fi ;;
  *)
    shown=$(printf '%s' "${2:-}" | tr -cd '[:alnum:] ._-' | cut -c1-30)
    echo "Doorbell does not know '$shown', so nothing changed. Type /doorbell:silent, /doorbell:silent off or /doorbell:silent status."
    if is_silent; then echo "Silent mode is on."; else echo "Silent mode is off."; fi ;;
esac
exit 0
