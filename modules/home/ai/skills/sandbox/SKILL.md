---
name: sandbox
description: "Handle Pi's macOS sandbox blocking a command, tool, or file access. Use whenever a command fails with 'Operation not permitted' / EPERM, when reading or writing a path is denied by the sandbox, or when the user mentions the sandbox blocking work."
---

# Sandbox

Pi runs under macOS `sandbox-exec` with the profile at
`modules/home/ai/sandbox.sb`. The profile is read when `pi` starts, so edits
only take effect after Pi restarts. The workspace (`CWD`), `/private/tmp`,
`$TMPDIR`, `~/.pi/agent`, `~/.cache/nix`, and a few explicit paths are
writable; most of `$HOME` (including `~/Library`) is not. Writes to `*.env`,
`*.env.*`, `*.pem`, and `*.key` are denied everywhere.

## When the sandbox blocks something

1. **Recognize it.** A path operation failing with `Operation not permitted`
   inside Pi's shell/tools is usually the sandbox, not normal Unix permissions.
   `No such file or directory` is not a sandbox denial — check the path first.
   Do not work around the sandbox (copying files elsewhere, using another
   process, etc.) without telling the user.

2. **Tell the user.** State the exact command/tool, path, and error, and what
   access is needed. Propose the narrowest rule that fixes it.

3. **Ask permission before changing the sandbox.** Ask the user if it is OK to
   modify `modules/home/ai/sandbox.sb` (and restart Pi). Wait for explicit
   approval.

4. **Make the minimal change.** Add an allow rule for the specific path or
   subpath, keeping explicit deny rules last so they still win. Do not widen
   permissions or remove `.env` / key / `~/Library` denies unless asked.
   Changes to `modules/home/ai/sandbox.sb` apply on restart; changes to
   `modules/home/ai/pi.nix` require a home-manager rebuild.
   If the sandbox also blocks editing the profile (for example the workspace
   itself is denied), give the user the exact patch/command to apply outside
   the sandbox instead of trying to bypass it.

5. **Restart Pi afterwards.** Because the profile is loaded at process start,
   run the restart helper:

   ```sh
   ~/.agents/skills/sandbox/restart-pi.sh
   ```

   It opens a new Pi block through Rex (outside the old sandbox, resuming the
   same session and working directory) and then closes the old block, killing
   the current Pi process. Warn the user that the current conversation will
   reopen in the replacement block. Only run it after asking permission.
   If Rex is unavailable or the helper is missing, create a small temporary
   script that kills this Pi process and instruct the user to run
   `pi --session "$PI_SESSION_ID"` in the same directory.
