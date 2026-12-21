# Discobox tour

A hands-on tour of the Discobox interface and what a box can do: the window
and its leader key, shells, the console, tools, SSH and Git, ports, the
desktop, secrets, the audit, and harnesses.

## Run it

From your host:

```sh
discobox run discobox-ai/tour
```

The tour opens full screen before your harness starts. Use the mouse or the
keyboard. The tour itself needs no agent account; continuing into an agent may
ask you to sign in (the shell harness needs none).

It has 12 chapters:

- **The quick start**, the first 4 chapters, takes about 10–15 minutes: what
  a box is and your source in it, opening a shell to run something, opening a
  port, and leaving and coming back to the box. It ends with a choice: continue
  to your harness, or read on.
- **The other 8 chapters are optional**, in any order: the window, the
  console, tools, SSH and Git, the desktop, secrets and requests, the audit,
  and harnesses. All 12 take about 45 minutes.

The window needs to be at least 40 columns by 19 rows.

## Leave it

After **Begin the tour** (or **Resume the tour**), the chapter list ends with two entries:

- **Continue to my harness** (or press `c`) starts your harness. Later
  launches of this box skip the tour.
- **Exit tour** (or press `q`, or Ctrl-C at any time) leaves you at a shell
  without starting your harness. The tour shows again on the next launch.

## Replay it

To come back for the optional chapters, or any other, run this from a shell
in the box:

```sh
.discobox/scripts/pre-harness --replay
```

The tour remembers which chapters you have opened, and **Resume the tour**
opens the first one you have not. Pick any other from the chapter list.

## Come back

Press Ctrl-A, then `d`, to detach; the box keeps running. Reattach from your
host:

```sh
discobox attach BOX
```

## Clean up

Once you have collected anything you want from the box, archive it from your
host:

```sh
discobox rm BOX
```

`BOX` is the box's name or ID; `discobox ls` lists them.
