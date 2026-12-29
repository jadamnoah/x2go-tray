# x2go-tray

A small system tray monitor for [X2Go](https://wiki.x2go.org/) sessions on an X2Go server.

The tray icon sits on the physical desktop and shows whether any X2Go sessions
exist, and how many. Clicking it lists each session with its details and
resource usage.


## Features

- Tray icon with three states: idle (no sessions), running (at least one
  running session), and suspended (all sessions suspended). When the panel
  supports it, the session count is shown next to the icon.
- For each session: user, state (running or suspended), desktop type, display
  number, start time and uptime, and the client address when it can be read.
- Per-session resource usage:
  - **CPU %**, measured between refreshes (100% = one full core).
  - **Memory**, as summed RSS over the session's processes, with summed PSS in
    parentheses when readable. RSS counts shared libraries once per process, so
    PSS is the better estimate of actual memory use.
  - **Process count**.
- Refreshes every 3 seconds by default.
- Read-only by default. For your own sessions only, a **Terminate session…**
  entry is offered, and it asks for confirmation first.
- Autostart at login. It does not start inside an X2Go session (it exits when
  `X2GO_SESSION` is set), so the icon stays on the physical desktop.
- Single instance per user.

## Requirements

- Linux with an X2Go server installed
- Python 3 with PyGObject and GTK 3
- AyatanaAppIndicator3 or AppIndicator3 (falls back to `Gtk.StatusIcon`)
- No root access is needed

On Debian/Ubuntu:

```sh
sudo apt install python3-gi gir1.2-gtk-3.0 gir1.2-ayatanaappindicator3-0.1
```

## Install

Install into your home directory:

```sh
./install.sh
```

This copies:

- `x2go-tray` to `~/.local/bin/x2go-tray`
- icons to `~/.local/share/x2go-tray/icons/`
- an autostart entry to `~/.config/autostart/x2go-tray.desktop`

## Usage

Start it on the physical desktop:

```sh
~/.local/bin/x2go-tray &
```

Print the current sessions without the tray:

```sh
x2go-tray --status
```

Stop it:

```sh
pkill -f '^python3 .*/.local/bin/x2go-tray'
```

To stop it from starting at login, remove `~/.config/autostart/x2go-tray.desktop`.

### Environment variables

| Variable | Default | Meaning |
| --- | --- | --- |
| `X2GO_TRAY_REFRESH` | `3` | Refresh interval in seconds |
| `X2GO_TRAY_ALLOW_TERMINATE` | `1` | Set to `0` to hide the Terminate action |
| `X2GO_TRAY_ALLOW_IN_SESSION` | unset | Set to `1` to allow starting inside an X2Go session |

## How it works

- Sessions are found from the running `x2goagent` processes (the session id is
  in the `-name X2GO-<session id>` argument) and from `x2goruncommand`
  processes. The session id encodes the user, display, start time, session type,
  and desktop.
- The state comes from the `state` file in the session directory under
  `/tmp/.x2go-<user>/`, falling back to the session log.
- The client address comes from `SSH_CLIENT` in the session's environment,
  which is readable only for your own processes.
- Processes are attributed to a session by walking the descendants of its
  `x2goagent` and `x2goruncommand`, plus any of your own processes whose
  `X2GO_SESSION` environment variable names the session (this catches
  processes that were reparented to init).
- The X2Go session database is not used, so the app works even when the setgid
  database wrapper cannot run.
- Terminate sends SIGTERM to the session leader's process group and to the
  `x2goagent`, the same way `x2goterminate-session` does, after checking that
  the processes still belong to that session and to you.

## Limitations

- Other users' sessions are shown from what is readable without root. Their
  client address is unavailable, and their state is unavailable if their session
  directory cannot be read. Their memory is shown as RSS only when PSS cannot
  be read.
- Sessions that have already ended are not listed, even if their session
  directory is left behind.
- The Terminate action was written to match `x2goterminate-session` but has
  not been exercised against a live session.

## License

MIT
