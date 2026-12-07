# Touchbar Claude

A little Claude guy on your MacBook Touch Bar that shows what Claude Code is doing!

<img width="900" alt="image" src="https://github.com/user-attachments/assets/f6561446-86c8-4908-834e-499452944474" />

<br>

## What it shows (╭ರ_•́)

#### Ready

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-20 at 5 11 59 PM" src="https://github.com/user-attachments/assets/058f16f5-76c1-4f45-9292-b77e7c42cda8" />

<br>

#### Building

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-20 at 5 12 16 PM" src="https://github.com/user-attachments/assets/f3cc5c26-6fd3-4e77-859f-e0691de239e5" />

<br>

#### Needs you

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-20 at 5 14 10 PM" src="https://github.com/user-attachments/assets/0b59dc49-53f1-4e6f-96f6-c5e7075de15d" />

<br>

#### Done

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-20 at 5 12 22 PM" src="https://github.com/user-attachments/assets/a2861c89-4eed-4410-bb4d-6cda91e292b5" />

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-20 at 5 12 19 PM" src="https://github.com/user-attachments/assets/7c75d239-2dea-45ea-bd3e-bbdf167442d4" />

<br>

#### Napping

No keyboard or mouse for 5 minutes while Claude is idle, and it curls up for a nap. When you're back it wakes up, and if a session finished while you were away it waves with a ✓.

<img width="660" height="30" alt="Napping, then waking up and waving" src="design/mockups/sleep-touchbar.gif" />

<br>

#### Running hot

When macOS says your Mac is running warm or hotter, it hammers a couple of times, puts the hammer down and fans itself.

<img width="660" height="30" alt="Hammering, then fanning itself" src="design/mockups/hot-touchbar.gif" />

<br>

#### Compacting

When Claude compacts a long conversation, it smacks a messy stack of papers flat and shows how much smaller it got.

<img width="660" height="30" alt="Squashing a stack of papers" src="design/mockups/compact-touchbar.gif" />

These three work the same in the Claude desktop app and in Terminal, and none of them asks for any permission: macOS only tells Touchbar Claude how long ago you last pressed a key (never which key) and how warm the Mac is.

<br>
<br>

## Tap and hold (｡- .•)

- **Tap** the mascot to jump back to your Claude session.
- **Hold** the mascot to see details about the session.

What you see depends on where you're using Claude Code:

| Detail | Claude app | Terminal |
|---|:---:|:---:|
| Model and effort | ✓ | ✓ |
| Context used | ✓ | ✓ |
| Context limit | – | ✓ |
| 5-hour and weekly usage | – | ✓ |
| Project and branch | ✓ | ✓ |

#### Claude app

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-30 at 1 19 04 AM" src="https://github.com/user-attachments/assets/8e0b7f41-957c-474d-b4ed-5280b057588b" />

<br>

#### Terminal

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-30 at 1 20 00 AM" src="https://github.com/user-attachments/assets/5912ab0d-c8c7-4812-9372-39adf184c05e" />

<br>

### Why can't I see my usage limits? (≖_≖ )

Claude Code only shares usage limits with Touchbar Claude in Terminal, and only for Claude subscriptions, not API keys.

Touchbar Claude hides them when they might be out of date, so you'll see them:

- after Claude's first reply in a Terminal session
- for up to 5 minutes after Claude's latest reply
- when the Touch Bar is showing that Terminal session

If they're missing, send a message in Terminal and hold the mascot again.

If you use your own status line, see [Already have a status line?](#already-have-a-status-line)

<br>

## Install („• ֊ •„)

Open Terminal and go to the project folder:

```bash
cd path/to/touchbar-claude
```

Run the installer. It builds the app, sets up the Claude Code hooks and starts it:

```bash
./install.sh
```

To have it start on its own every time you log in, run this once instead:

```bash
./install.sh --login
```

### Already have a status line?

The installer leaves your status line in place, so the context limit and usage won't show on the Touch Bar.

To get both, add this near the top of your status line script:

```bash
input=$(cat)
[ -x "$HOME/.claude/claudebar/claudebar-statusline.sh" ] && printf '%s' "$input" | "$HOME/.claude/claudebar/claudebar-statusline.sh"
```

If your script already has a line like `input=$(cat)`, add only the second line below it, using your own variable name. This works for shell scripts (bash, zsh or sh).

Thanks to [@TheIrrelevant](https://github.com/TheIrrelevant) for the tip!

<br>

## Everyday use (๑'ᵕ'๑)⸝*

You only need to install once. After that:

- **Start it** (for example after restarting your Mac): `open "build/Touchbar Claude.app"`
- **Restart it:** press and hold the Touch Bar, then tap the small ↻ at the right end
- **After changing the code:** `./build.sh`, then restart it (↻ above)
- **Stop it:** `pkill -x TouchbarClaude`
- **Nap sooner or later:** `defaults write com.touchbarclaude.app awayMinutes -float 10` (default 5), then restart it
- **See the hot animation without a hot Mac:** `defaults write com.touchbarclaude.app forceHot -bool true` (undo with `defaults delete com.touchbarclaude.app forceHot`)
- **Menu bar icon:** hidden, so Touchbar Claude lives only on the Touch Bar. To bring it back (for Preview animation and the other options), delete the `statusItem.isVisible = false` line in `Sources/main.swift` and run `./build.sh`

<br>

<img width="307" height="233" alt="image" src="https://github.com/user-attachments/assets/55aa0922-937b-41c1-bb30-450b2f58749b" />

<br>

## Updating 〜⁠(⁠꒪⁠꒳⁠꒪⁠)⁠〜

Touchbar Claude doesn't update itself. To get the latest version, go to the project folder and pull the changes:

```bash
cd path/to/touchbar-claude
git pull
```

Then run the installer again. It rebuilds the app, refreshes the Claude Code hooks and restarts Touchbar Claude:

```bash
./install.sh
```

If you set it up to start at login, use `./install.sh --login` instead.

To hear about new versions, click **Watch → Custom → Releases** at the top of the GitHub page.

<br>

## Uninstall (•́ ᴖ •̀)

```bash
./install.sh --uninstall
```

<br>

## License

Made by [Janelle Tan](https://github.com/nokzon). Released under the [MIT License](LICENSE).

If you share or build on this, please keep the copyright notice and link back here.

The MIT License also applies to all earlier versions of this project.
