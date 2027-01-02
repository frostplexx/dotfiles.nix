---
name: rex-background
description: Run long-running scripts and commands in background Rex panes and have them call back to the agent when they finish, fail, or need attention. Use when a build, test suite, download, deploy, or other slow command shouldn't block the conversation, or when writing scripts that notify the agent.
---

# Background jobs with Rex

Rex runs commands in real terminal panes that outlive a single tool call. A
background script can call back into the agent's pane, so the agent doesn't
block or poll.

## How the callback works

The agent runs in a Rex pane identified by `$REX_BLOCK`. A background script
notifies the agent by typing a message into that pane and pressing Enter:

```sh
rex send --submit -b "$REX_AGENT_BLOCK" '[bg build] finished OK. log=/tmp/bg-build.log'
```

`rex send --submit` pastes the text and presses Enter as one piece of input.
In Pi, Enter while busy queues a steering message; when idle it starts a new
turn. The message arrives as if the user had sent it.

- Send **one short line**, prefixed `[bg NAME]`, so the agent recognizes it as a
  job callback and knows what it refers to.
- The text is pasted literally into whatever program is running in the agent's
  pane. Only use this while the agent is running there; if the pane is a shell,
  the text is submitted as a shell command.
- Don't spam progress. Call back on meaningful state changes: done, failed, or
  blocked waiting for a decision.

## Start a background job

Keep the job in the agent's session (omit `-s`), start it without taking focus,
and pass the agent's block ID so the script can call back. Write the work as a
script instead of inlining complex shell quoting:

```sh
#!/bin/sh
# bg-build.sh — runs in the job pane; REX_AGENT_BLOCK is set by `rex run --env`
log=/tmp/bg-build.log
make build >"$log" 2>&1
status=$?
if [ "$status" -eq 0 ]; then
  rex send --submit -b "$REX_AGENT_BLOCK" "[bg build] finished OK. log=$log"
else
  rex send --submit -b "$REX_AGENT_BLOCK" "[bg build] failed exit=$status. log=$log"
fi
```

```sh
agent_block="$REX_BLOCK"   # or: rex whoami --json | jq -er '.block_id'
created=$(rex run --focus=false --keep-open -c "$PWD" --label 'bg:build' --json \
  --env "REX_AGENT_BLOCK=$agent_block" -- sh ./bg-build.sh) || exit
job_block=$(printf '%s' "$created" | jq -er '.block_ids[0]') || exit
```

Notes:

- Inside the script, `$REX_BLOCK` is the **job's own** pane. Always pass
  `-b "$REX_AGENT_BLOCK"` to `rex send`; without `-b` the callback is typed
  into the job itself.
- `--env NAME=VALUE` is saved with the terminal, so don't pass secrets this way.
- `--focus=false` leaves focus where it was. `--keep-open` keeps the pane and
  its output visible after the script exits; drop it if you only use a log file.
- Redirect long output to a log file and mention its path in the callback.
  Terminals keep only about 64 MiB of scrollback, so logs are more reliable
  than capturing the pane.
- Don't pass `--wait`; that makes `rex run` block until the script exits.

After launching, tell the user what you started and that you'll be notified
when it finishes. Then continue with other work, or end the turn.

## When a callback arrives

Messages starting with `[bg NAME]` are notifications from jobs you started.
Read the log or inspect the job pane, then continue the task or report the
result to the user. The callback is one-way: it tells you what happened, not
what to do.

If the script needs an answer from the agent, have it write its question to a
file or include it in the callback; the agent can reply by writing a response
file the script watches, or by signaling the job pane.

## Inspect, wait, or stop a job

```sh
rex capture -b "$job_block" --trim --unwrap    # recent screen/scrollback
rex block call -b "$job_block" process        # running? last_exit?
rex wait "$job_block" --for 30s --json        # block briefly if you need the result now
rex send-key -b "$job_block" ctrl+c           # interrupt it
rex block close "$job_block"                  # close the pane when done
```

- To recover the agent's block ID in the agent pane, run
  `rex whoami --json | jq -er '.block_id'`. Inside a background job,
  `$REX_BLOCK` is the job's own block, not the agent's block.
- Use full block IDs for inspection and cleanup. Close panes you opened once
  their output is no longer needed.
- If the user asks for status before a callback arrives, inspect the log and
  `process` state instead of waiting blindly.

## Optional: show job state in Rex

The job can report its status to the Rex UI with the Program Status Protocol,
so its tab and the session picker show working, done, or error:

```sh
status() {
  printf '\033]7501;state=%s:app=bg:msg=%s\033\\' "$1" "$(printf '%s' "$2" | base64 | tr -d '\n')"
}
status working "building"
# ... on exit:
status done "build finished"    # or: status error "build failed"
```

This is cosmetic for the user; the `rex send` callback is what reaches the
agent.
