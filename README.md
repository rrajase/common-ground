# Common Ground

*UCS Land Use 2025–2026*

A Godot 4.5 local multiplayer board game about land-use negotiation. Four players pick community roles and shape a shared landscape over four rounds: proposing projects, debating placements, voting, and dealing with random events.

## Getting Started

### Requirements

- **Godot 4.5.** Older versions won't open the project.
- No external dependencies. The `addons/godot_mcp` folder is editor-only and isn't needed to play.

### Run from the editor

1. Clone the repo.
2. Open `project.godot` in Godot 4.5.
3. Press **Play** (F5). The game starts at `MainMenu.tscn`.

Two autoloads run for the whole session (set in `project.godot`):

| Autoload       | Path                                       | Purpose                                            |
| -------------- | ------------------------------------------ | -------------------------------------------------- |
| `Global`       | `scripts/global.gd`                        | Shared game state. Emits `metrics_changed`.        |
| `AudioManager` | `scenes/audio/AudioManager.tscn`           | Music, SFX, exposition voiceovers.                 |

### Web export

A `Web` export preset is already configured. It builds to `exports/ucs-hosting-test/index.html`.

1. Install Godot's Web export templates (Editor → Manage Export Templates).
2. Project → Export → select **Web** → **Export Project**.
3. Threads are off (`variant/thread_support=false` in `export_presets.cfg`), so any static HTTP server works. From inside the export directory:

   ```sh
   python3 -m http.server
   ```

   Don't open `index.html` directly via `file://`. Browsers won't fetch the `.pck` over that scheme.

## Game Flow

Each round follows the same pattern: every player proposes a project, the group debates and votes, then a random event hits. After round 4 (or whenever funds drop below 5) the game ends and metrics decide win/lose.

```
MainMenu
  → Exposition          (3-page story intro)
  → Roles               (roll to assign roles, click for detail popups)
  → [Round 1–4]
      Start             (metrics overview w/ hover cards)
      → GameScreen
          Proposal × 4  (pick a card & place it on the grid)
          → Discussion  (2-min timer, can edit positions)
          → Voting      (each player votes, abilities optional)
          → Outcome
              Won             (card passes)
              RollToNegotiate (Corp land — 2d6 + votes ≥ 8)
              LocalFarmerVeto (veto → EventScene, allow → Won)
          → EventScene  (random event, tiered by protection)
          → Summary     (round breakdown, apply changes)
      → [next round, or End if round 4 / fund < 5]
  → End                 (win/lose + role crowns)
```

## Directory Structure

```
├── project.godot                # Entry point; main scene = MainMenu.tscn
├── default_bus_layout.tres      # Audio bus layout
├── export_presets.cfg           # "Web" preset → exports/ucs-hosting-test/
├── README.md
├── addons/
│   └── godot_mcp/               # Editor addon (not required at runtime)
├── assets/
│   ├── audio/
│   │   ├── music/               # Background tracks
│   │   ├── sfx/                 # Sound effects
│   │   └── voiceovers2/         # Exposition voice lines
│   ├── cards/
│   │   ├── event_cards/data/    # EventCardData .tres (Drought, Flood, Heatwave)
│   │   ├── land_cards/          # Land-type card art
│   │   ├── option_cards/data/   # LandOptionCardData .tres (8 land options)
│   │   └── role_cards/          # Role display art
│   ├── dice/                    # Dice sprites for Roll-to-Negotiate
│   ├── fonts/                   # VT323, Tomorrow, Terminal-Grotesque
│   ├── map/                     # Board art
│   ├── metric_icons/            # Metric chip icons
│   ├── themes/                  # .tres theme files
│   ├── v1-pixel-art/            # Pixel art for cards and player icons
│   └── vfx/                     # Visual effects
├── scenes/
│   ├── audio/                   # AudioManager (autoload)
│   ├── cards/                   # Card UI scenes
│   ├── events/                  # EventScene
│   ├── exposition/              # Story intro + role assignment
│   ├── game_structure/          # MainMenu, GameScreen, Start, Summary, End
│   ├── grid/                    # Board / grid scenes
│   ├── metrics/                 # MetricsTable + MetricChip
│   ├── ui/                      # HowTo, MenuButtons
│   ├── voting/                  # VotingUI, DiscussionUI, outcome scenes
│   └── deprecated/              # Legacy scenes; not in current flow
├── scripts/
│   ├── global.gd                # Autoload — shared game state
│   ├── audio/, cards/, events/, exposition/, game_structure/,
│   │   grid/, metrics/, ui/, voting/
│   └── deprecated/              # Legacy scripts
├── shaders/
├── simulation/                  # (currently empty)
└── exports/
    └── ucs-hosting-test/        # Web build output
```

## Architecture Overview

### Global state

**`scripts/global.gd`**

The autoload singleton. Setters on the four metrics emit `metrics_changed`, and `MetricsTable` re-renders off that signal.

Defaults:

| Metric                                  | Default |
| --------------------------------------- | ------- |
| `community`, `economy`, `environment`   | `0`     |
| `landvalue`                             | `25`    |
| `fund`                                  | `100`   |

Goals:

| Type       | Value | Source                                                   |
| ---------- | ----- | -------------------------------------------------------- |
| Base goal  | `50`  | `community_goal`, `economy_goal`, `environment_goal`, `landvalue_goal` |
| Role goal  | `100` | `goal_value` per role in the `ROLES` dict                |

Role keys are lowercase: `"comm"`, `"econ"`, `"env"`, `"farm"`.

The singleton also tracks `current_round` (1–4), `proposals`, the winning card (`winning_card_data`, `winning_role_key`, `winning_card_land`), `placed_cards`, ability flags (`used_ability`, `double_environment`, `halve_cost`, `can_veto`), `votes` and `winner`, tile counts (`open_corp_tiles`, etc.), and the per-round event snapshot. Four static helpers handle role lookups and dictionary builders: `role_name`, `role_color`, `make_voted_dict`, `make_ability_dict`.

### Core loop

**`GameScreen.gd`, `RoundManager.gd`, `TurnManager.gd`**

`GameScreen` is the main scene controller. It runs proposal → discussion → voting → outcome inside a single round and owns the shared UI (top text, finalize/cancel buttons, card box, metrics table). It emits `proposal_finalized` when a player commits to a placement.

`RoundManager` sequences the four rounds and the four turns inside each. When all four players have proposed, it kicks off discussion. `TurnManager` is the small piece that hands turn changes back to the proposal system.

### Discussion phase

**`discussion_ui.gd`, `DiscussionTimer.gd`**

Two-minute timed deliberation. The timer pulses red in the last 10 seconds. Each placed card becomes a preview overlay; clicking one opens its detail card and metric preview, then exposes an Edit Position button. Editing unlocks the icon for re-drag and validates on confirm. An invalid drop or a cancel rubber-bands the icon back to its original spot. When the timer ends, `discussion_ended` fires and the screen transitions to voting.

### Voting phase

**`voting_ui.gd`**

Vote buttons spawn over each board icon. Every player picks one project. The Community Leader's ability lets them cast an extra vote, and ties resolve randomly.

Ability effects apply when the winning card is stored to `Global`:

- **Environmentalist:** doubles the environment value
- **Green Economist:** halves the cost

If the winner landed on Local Farmer land, veto eligibility gets set here too.

### Grid & board

**`GridScene.gd`, `GridManager.gd`, `BoardIcon.gd`, `CardDragController.gd`**

`GridScene` wraps the board, re-spawns previous rounds' winners, and exposes `spawn_card`, `is_card_placement_valid`, `get_land_type`, and `remove_last_card`.

`GridManager` owns the placement logic. Land types are `BG=1`, `Corp=2`, `Local=3`, `Abandoned=4`. Tile size is 128px. Validation enforces single-layer footprints, Floodplain river rules, and collision checks.

`BoardIcon` is a placed card. `set_card_for_grid` scales the sprite and collision shape to fit the card's `grid_size`. `CardDragController` handles drag-and-drop with green/red snap tinting and rubber-bands invalid drops.

### Cards

**Data:** `LandOptionCardData.gd`, `EventCardData.gd` (pure `Resource` classes, no functions).

- **`LandOptionCardData`** — `name`, `description`, `image`, `env`, `comm`, `econ`, `land_value`, `grid_size`, `cost`, `protection`, plus per-round effects.
- **`EventCardData`** — `name`, `description`, `image`, `icon_index`, plus three tiers of `env`/`comm`/`econ`/`land_value`/`money` effects keyed by protection count (0 / 1 / 2+).

**UI:** `LandOptionCard.gd` (in-game card with flip; first click spawns a `BoardIcon`), `ProposalDetailCard.gd` (popup detail view, populated via `populate(card_data)`), `EventCard.gd` (event display, shows non-zero metric rows across protection tiers).

### Metrics

**`MetricsTable.gd`**

Listens to `Global.metrics_changed`. Two modes: full panel and compact 80×220 strip. Metric updates animate. Preview overlays show projected values with colored deltas. Progress bars use a red → yellow → green gradient with markers at 50 (✓ base goal) and 100 (♛ role goal).

### Events

**`events/EventScene.gd`**

Loads every `EventCardData` from `assets/cards/event_cards/data/`, then runs Start → Shuffle (4s) → Reveal → Effects. The Effects step shows three protection-tier panels (0, 1, 2+) and highlights the active tier based on how many placed cards' `protection` matches the event name. On dismiss, the snapshot stores to `Global` and the Summary scene loads.

### Summary

**`summary.gd`**

A three-column round breakdown:

1. **Card Effects** — the winning card's metrics, plus a Passives subsection summing per-round effects from all previously placed cards.
2. **Event Effects** — from the random event.
3. **Land Effects** — unused Corp tiles get `econ-1 / env-1 / comm-1` each. Unused Local tiles get `econ+1 / env-1 / lv+1` each.

Ability flags (`halve_cost`, `double_environment`) reset after applying. The screen routes to End when `current_round == 4` or `fund < 5`.

### Outcomes

**`won.gd`, `RollToNegotiate.gd`, `local_farmer_veto.gd`**

- **Won.** Shows a per-card-type message, then `EventScene`.
- **RollToNegotiate.** Corp land. Animates 2d6 and tests `roll + votes ≥ 8`. Failure removes the card; success routes to Won.
- **LocalFarmerVeto.** The Local Farmer chooses. Veto skips the card straight to `EventScene`; allow routes to Won.

### End

**`end.gd`**

Win condition: every metric ≥ 50. Lose otherwise. Crown badges light up for any role whose individual metric ≥ 100. `playAgain()` resets `Global` and returns to `MainMenu`.

### Pre-game scenes

**`exposition.gd`, `roles_*.gd`, `start.gd`, `how_to.gd`, `ui_how_to.gd`**

`exposition.gd` plays the three-page story intro, then loads the Roles screen. The Roles screen rolls through all 24 permutations with animation, assigns lowercase role keys to `Global.player1..4`, and shows info popups on click.

`start.gd` is the round-start screen: staggered fade-ins, two-zone progress bars (✓ at 50, ♛ at 100), and hover cards for goal info, player number, and ability status.

The tutorial (`how_to.gd`, `ui_how_to.gd`) is a 7-topic hub plus a 14-page UI walkthrough that links out to the Google Doc rulebook.

### Legacy code

`scripts/deprecated/` and `scenes/deprecated/` hold older flow scenes and test scaffolds (`description.gd`, `chosen.gd`, `objective.gd`, `details.gd`, and others). Nothing in the current flow reaches them.

## Signal Flow

```
Proposal:
  GameScreen.proposal_finalized → TurnManager → Global.proposals.append()
                                → RoundManager.turn_finished() → next turn or deliberation

Discussion:
  DiscussionTimer.timer_ended → discussion_ui cleanup → discussion_ended
                              → GameScreen → transition to VotingUI

Voting:
  voting_ui.voting_completed → GameScreen → route to outcome scene by land type

Metrics:
  Global.metrics_changed → MetricsTable._refresh_from_global()
```
