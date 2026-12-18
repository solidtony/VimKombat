# VK (VimKombat) — Puzzle Fighter-Style MK I & II Arena for Vim

A native Vim plugin that puts all **14 classic Mortal Kombat I & II warriors** in a Super Puzzle Fighter-style horizontal arcade arena at the bottom of Vim — fighting smoothly in real time based on the complexity of your Vim commands and how aggressively you code.

## Roster (All 14 MKI & MKII Playable Warriors)

| Game | Fighters |
| :--- | :--- |
| **Mortal Kombat I (7)** | `subzero`, `scorpion`, `liukang`, `raiden`, `johnnycage`, `sonya`, `kano` |
| **Mortal Kombat II (7)** | `kunglao`, `kitana`, `mileena`, `jax`, `baraka`, `reptile`, `shangtsung` |

Each warrior features a **distinct Puzzle Fighter chibi head** (ninja hoods, Raiden's conical hat, Kung Lao's razor hat, Johnny Cage's sunglasses, Kano's glowing red cyber eye, Sonya's ponytail, Liu Kang's Shaolin headband, Jax's flattop, Baraka's Tarkatan grin, Shang Tsung's sorcerer topknot), a **custom multi-color palette** via Vim `+textprop`, signature projectiles/VFX, and a **unique 3-act Fatality** at the end of every fight!

## Features

- **Moves Scale With Vim Complexity**:
  - `h`/`j`/`k`/`l` → Quick Punch / Snap Kick (aggressive anti-spam cooldown!)
  - `w`/`b`/`e`/`$`, normal edits, steady coding → Heavy Uppercut / Combo
  - `gg`/`G`/`{`/`}`, `Ctrl-W`, operators (`ciw`, `dd`, `yap`), code bursts → **Signature Special 1** (Ice Ball, Spear, Lightning Bolt, Razor Hat, Steel Fan, Acid Spit, Flaming Skull, etc.)
  - Ex commands (`:vsplit`, `:make`, etc.) & rapid coding → **Signature Special 2**
  - Complex Ex commands (`:s///`, `:g//`, ranges/pipes), `:w` save after edits, or 100% Super Meter → **Super Finisher!**
- **Aggressive Anti-Spam Cooldown**: Mashing `hjkl` or holding a single key drops `100% → 35% → 0%` and gets visibly **BLOCKED** until cooldown clears or you use real Vim motions/code.
- **Smooth ~8 FPS Animations & End-of-Fight Fatalities**: Interpolated lunges, recoils, and 8-step projectiles run smoothly at `120ms` in memory. Every K.O. triggers `FINISH HIM!` → the winner's **3-act Fatality** (ice shatter, flaming skull cremation, electrocution skeleton zap, acid melt, soul steal, etc.) → automatic next round in Arcade Ladder mode with persistent win tracking at the bottom.
- **Horizontal-Only Height-Locked Window**: Opens at the bottom (`botright split`) with `winfixheight` locked so splits never bloat its height; vertical split attempts (`Ctrl-W H`/`L`) are blocked/snapped back horizontally while `Ctrl-W J`/`K` and `Ctrl-W +`/`-` remain supported.

## Quick Try

```sh
vim --cmd "set rtp+=/home/solidtony/Downloads/projs/tamagotchi/vimkombat" -c VKOpen
```

## Commands & In-Arena Keys

| Command | Description |
| :--- | :--- |
| `:VKOpen` / `:VKClose` / `:VKToggle` | Open, hide, or toggle the horizontal arena |
| `:VKFighter [name]` | Pick or cycle your fighter (tab-completes all 14!) |
| `:VKOpponent [name\|random]` | Pick a fixed rival or `'random'` Arcade Ladder |
| `:VKRoster` | View all 14 MKI & MKII fighters, Fatalities & wins |
| `:VKStatus` | Show HP, wins, Fatalities, streaks, combos & stats |
| `:VKProfile [name]` | List or switch saved profiles |
| `:VKReset[!]` | Reset win counter and restart Round 1 |

Inside `__VimKombat__`: `s` cycle fighter | `o` cycle opponent | `R` roster | `r` reset | `i` status | `p` profile | `?` help | `q` hide.

## Configuration

```vim
let g:vk_player_fighter = 'subzero' " any of the 14 MK I & II fighters
let g:vk_ai_fighter = 'random'      " 'random' (Arcade Ladder) or specific fighter
let g:vk_auto_open = 1
let g:vk_window_height = 13
let g:vk_force_horizontal = 1
let g:vk_ai_aggression = 'normal'   " 'chill' | 'normal' | 'spicy'
let g:vk_tick_ms = 120
```

## Running Tests

```sh
./vimkombat/tests/run_tests.sh
```
