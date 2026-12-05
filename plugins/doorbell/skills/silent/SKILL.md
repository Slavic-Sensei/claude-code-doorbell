---
name: silent
description: Turns Doorbell's silent mode on (/doorbell:silent) or off (/doorbell:silent off), or tells whether it is on (/doorbell:silent status). It sets the same switch as Silent mode in Doorbell's options. In silent mode only prompts that need the user ring.
disable-model-invocation: true
argument-hint: "[off | status]"
allowed-tools: Bash(bash "${CLAUDE_PLUGIN_ROOT}/scripts/silent.sh" *)
---

!`bash "${CLAUDE_PLUGIN_ROOT}/scripts/silent.sh" "${CLAUDE_PLUGIN_DATA}" '$ARGUMENTS'`

The lines above are Doorbell's answer to the user's command, which has already been carried
out. Pass the answer on to the user in one to three sentences, in the language of the
conversation. Do not run any command and do not change any setting.
