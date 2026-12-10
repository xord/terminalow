# Terminalow

A terminal emulator for macOS, written in Ruby.

<img width="600" alt="Screenshot" src="https://github.com/user-attachments/assets/d3640882-83d9-4a14-89ae-6e160c2dc38e" />

On [reflex-terminal](https://github.com/xord/reflex-terminal), which puts
`libghostty-vt` of [Ghostty](https://github.com/ghostty-org/ghostty) on
[Reflex](https://github.com/xord/reflex): the terminal itself is theirs,
and Terminalow is the window around it, with the clipboard, the menu and
the bell.


## Install

Download the zip of the latest version from
[Releases](https://github.com/xord/terminalow/releases), and move
`Terminalow.app` in it into Applications. It needs macOS 13 or later.

The shell starts in your home directory.


## Usage

| Key         | What it does                  |
|-------------|-------------------------------|
| `Cmd` + `N` | opens a new window            |
| `Cmd` + `W` | closes the window             |
| `Cmd` + `C` | copies the text selected      |
| `Cmd` + `V` | pastes the clipboard          |
| `Cmd` + `+` | makes the font larger         |
| `Cmd` + `-` | makes the font smaller        |
| `Cmd` + `0` | makes the font the first size |

They are in the menu bar too, in File, Edit and View.

- Text is selected by a drag, by a double click for a word, and by a
  triple click for a line.
- A right click shows a menu to copy and to paste.
- The window flashes for a bell.
- Option is the Meta key, as of Emacs.
- Each window has a shell of its own, and closes when the shell exits. The
  app quits with the last one.
- The place and the size of the window, and the size of the font, are
  those of the last time, kept in
  `~/Library/Application Support/Terminalow/settings.json`. A new window takes
  those of the one in front.

Every other key goes to the shell.


## Development

It needs:

- macOS
- Ruby 4.0.10, as `.ruby-version` has it, with Bundler
- Xcode, with its command line tools, to build the extensions of the gems;
  26 or later to package the app, for its icon of Icon Composer
- [Zig](https://ziglang.org/download/) 0.17.0, by which reflex-terminal
  builds `libghostty-vt`
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)
  (`brew install xcodegen`), to package the app

```bash
$ bundle install
$ bundle exec rake          # runs the app
$ bundle exec rake test
$ bundle exec rake package  # makes dist/adhoc/Terminalow.app
```

It does not run by the released gems yet, taking what the next version of
reflex-terminal has: wait for it a little.

Run from a terminal, the shell starts in the directory it is run from.

With the [xord/all](https://github.com/xord/all) monorepo, put this
repository in it, next to its libraries, and they are taken in place of the
released gems.

A version is released by `rake changelog:update` and a commit of
`ChangeLog.md`, which raises `VERSION`: pushed, it is tested, tagged and
released on GitHub Actions.

How to contribute is in [CONTRIBUTING.md](CONTRIBUTING.md).


## License

[MIT](LICENSE). The licenses of what the app is built of, as Ruby and
Ghostty, are in `licenses.json` in the app.
