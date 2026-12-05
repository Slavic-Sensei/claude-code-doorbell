#!/bin/bash
#
# Purpose: Turn Doorbell's silent mode on or off, or tell whether it is on. In silent mode only
#          prompts that need the user ring: finished turns stay quiet, and turns that end with
#          an error or pause are listed in one banner without a sound (see notify.sh).
#          The switch is the option Silent mode, which this script sets the way the options
#          form does. Without the claude command it leaves a mark in the data directory instead.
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

# Claude Code fills in the folder. Anything but an absolute path means it did not, and a mark
# left anywhere else would silence nothing.
case "$data_dir" in
  /*) ;;
  *) echo "Doorbell could not tell where its data folder is, so nothing changed."; exit 0 ;;
esac
mark="$data_dir/silent"
summary="$data_dir/silent.summary"
settings="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json"
id="doorbell@$(basename "$data_dir" | sed 's/^doorbell-//')"   # doorbell-slavic-sensei: doorbell@slavic-sensei
claude_cmd="${DOORBELL_CLAUDE:-$(command -v claude)}"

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
is_silent() { [ -f "$mark" ] || [ "$(switch)" = "true" ]; }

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

case "$wanted" in
  ""|on)
    if is_silent; then
      echo "Silent mode was already on, so nothing changed."
    else
      clear_summary
      if set_switch true; then
        echo "Silent mode is on: its switch in Doorbell's options is on now."
      else
        mkdir -p "$data_dir"
        if ! : >"$mark"; then
          echo "Silent mode could not be turned on: Doorbell cannot write to $data_dir."; exit 0
        fi
        echo "Silent mode is on. Doorbell could not set its switch in the options, because the claude command is missing or failed, so a mark in Doorbell's data folder holds it instead."
      fi
    fi
    explain ;;
  off)
    was_on=0; is_silent && was_on=1
    rm -f "$mark"
    if [ "$(switch)" = "true" ] && ! set_switch false; then
      echo "Silent mode stays on: its switch in Doorbell's options is on, and Doorbell could not change it, because the claude command is missing or failed. Turn it off in /plugins, with the gear on Doorbell's row, or in /config."
      exit 0
    fi
    if [ "$was_on" = 1 ]; then echo "Silent mode is off: every alert rings again."; else echo "Silent mode was already off."; fi
    names=$(listed)
    [ -n "$names" ] && echo "Still in the silent-mode banner: $names."
    clear_summary ;;
  status)
    if [ "$(switch)" = "true" ]; then
      echo "Silent mode is on: its switch in Doorbell's options is on."; explain
    elif [ -f "$mark" ]; then
      echo "Silent mode is on, through a mark that /doorbell:silent left in Doorbell's data folder."; explain
    else
      echo "Silent mode is off: every alert rings."
    fi
    if is_silent; then
      names=$(listed)
      if [ -n "$names" ]; then echo "In the silent-mode banner: $names."; else echo "The silent-mode banner is empty."; fi
    fi ;;
  *)
    shown=$(printf '%s' "${2:-}" | tr -cd '[:alnum:] ._-' | cut -c1-30)
    echo "Doorbell does not know '$shown', so nothing changed. Type /doorbell:silent, /doorbell:silent off or /doorbell:silent status."
    if is_silent; then echo "Silent mode is on."; else echo "Silent mode is off."; fi ;;
esac
exit 0
