#!/bin/bash
#
# Purpose: Turn Doorbell's silent mode on or off, or tell whether it is on. In silent mode only
#          prompts that need the user ring: finished turns stay quiet, and turns that end with
#          an error or pause are listed in one banner without a sound (see notify.sh).
# Inputs:  $1 the plugin's data directory, as the skill /doorbell:silent fills it in.
#          $2 what the user typed after the command: nothing or on, off, or status.
# Outputs: A few sentences on stdout, for Claude to pass on. Exit code always 0: any other code
#          would abort the skill, and the user would see an error instead of the answer.

# terminal-notifier may live in a Homebrew prefix that the editor's PATH lacks.
PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
exec 2>/dev/null

data_dir="${1:-}"
wanted=$(printf '%s' "${2:-}" | tr -d '[:space:]' | tr '[:upper:]' '[:lower:]')

# Claude Code fills in the folder. Anything but an absolute path means it did not, and a mark
# left anywhere else would silence nothing.
case "$data_dir" in
  /*) ;;
  *) echo "Doorbell could not tell where its data folder is, so nothing changed."; exit 0 ;;
esac
flag="$data_dir/silent"
summary="$data_dir/silent.summary"

since() { /usr/bin/stat -f '%Sm' -t '%Y-%m-%d %H:%M' "$flag"; }

is_on_now() {
  local at
  at=$(since)
  echo "Silent mode is on${at:+ (since $at)}. Only prompts that need you ring: approvals, questions, plans and requests from MCP servers. Finished turns stay quiet, and turns that end with an error or pause are listed in one banner without a sound. This holds in every chat until you type /doorbell:silent off."
}

# The chats in the silent-mode banner, in one line: "web · Fix the login (error), docs (paused)".
listed() { awk -F'\t' 'NF { printf "%s%s (%s)", (n++ ? ", " : ""), $4, $1 }' "$summary"; }

# The banner and its list belong to one stretch of silent mode.
clear_summary() {
  rm -f "$summary"
  if command -v terminal-notifier >/dev/null; then terminal-notifier -remove doorbell-silent >/dev/null; fi
}

case "$wanted" in
  ""|on)
    if [ -f "$flag" ]; then
      echo "Silent mode was already on, so nothing changed."
    else
      mkdir -p "$data_dir"
      clear_summary
      if ! : >"$flag"; then
        echo "Silent mode could not be turned on: Doorbell cannot write to $data_dir."; exit 0
      fi
    fi
    is_on_now ;;
  off)
    if [ -f "$flag" ]; then
      rm -f "$flag"; echo "Silent mode is off: every alert rings again."
    else
      echo "Silent mode was already off."
    fi
    names=$(listed)
    [ -n "$names" ] && echo "Still in the silent-mode banner: $names."
    clear_summary ;;
  status)
    if [ -f "$flag" ]; then
      is_on_now
      names=$(listed)
      if [ -n "$names" ]; then echo "In the silent-mode banner: $names."; else echo "The silent-mode banner is empty."; fi
    else
      echo "Silent mode is off: every alert rings."
    fi ;;
  *)
    shown=$(printf '%s' "${2:-}" | tr -cd '[:alnum:] ._-' | cut -c1-30)
    echo "Doorbell does not know '$shown', so nothing changed. Type /doorbell:silent, /doorbell:silent off or /doorbell:silent status."
    if [ -f "$flag" ]; then echo "Silent mode is on."; else echo "Silent mode is off."; fi ;;
esac
exit 0
