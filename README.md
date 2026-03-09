# Common Ground
UCS Land Use 2025-2026

Godot 4.5 local multiplayer board game about land-use negotiation. 4 players pick community roles and compete to shape a shared landscape over 4 rounds — proposing projects, debating placements, voting, and dealing with random events.

## Directory Structure

```
├── assets/
│   ├── cards/event_cards/data/  # EventCardData .tres (Drought, Flood, Heatwave)
│   ├── cards/option_cards/data/ # LandOptionCardData .tres (8 land options)
│   ├── lv-art/                  # Pixel art for cards and player icons
│   ├── map/                     # Board art
│   └── themes/                  # .tres theme files
├── scenes/                      # .tscn scene files
│   └── events/
├── scripts/                     # .gd scripts
│   └── events/
├── fonts/                       # Font files (VT323, Tomorrow)
└── project.godot                # Entry point
```

## Game Flow

```
MainMenu
  → Exposition          (3-page story intro)
  → RolesLvairus        (roll to assign roles, click for detail popups)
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

## Scripts & Scenes

### `global.gd` — Global State

Autoload singleton. Metric setters emit `metrics_changed`.

| | Default |
|--|---------|
| `community`, `economy`, `environment` | `0` |
| `landvalue` | `50` |
| `fund` | `100` |

Base goals are all `75`. Role goals are all `150` (stored in `ROLES` dict).

Role keys are lowercase: `"comm"`, `"econ"`, `"env"`, `"farm"`.

Other state: `current_round` (1–4), `proposals`, `winning_card_data`, `winning_role_key`, `winning_card_land`, `placed_cards`, `used_ability`, `double_environment`, `halve_cost`, `can_veto`, `votes`, `winner`, `chosen`, tile counts (`open_corp_tiles`, etc.), event snapshot vars.

Has 4 static helpers: `role_name(key)`, `role_color(key)`, `make_voted_dict()`, `make_ability_dict()`.

---

### `GameScreen.gd` / `RoundManager.gd` / `TurnManager.gd` — Core Loop

`GameScreen` is the main scene controller. Emits `proposal_finalized(card_data)`, tracks `proposal_board_icons` (role_key → {node, local_pos}).

| Function | Description |
|----------|-------------|
| `start_proposal_phase(player_name, player_index)` | Sets up proposal UI for current player — round label, goal/ability text, opens card box. |
| `_on_mini_card_pressed(card_index)` | Shows detail card, spawns BoardIcon on grid, shows metric preview, closes cardbox. |
| `_on_finalize_pressed()` | Validates placement, emits `proposal_finalized`. Delegates to discussion_ui during edits. |
| `_on_cancel_pressed()` | Removes BoardIcon, reopens card box. Delegates to discussion_ui during edits. |
| `start_deliberation()` | Closes cardbox, initializes and starts discussion_ui. |
| `_on_discussion_ended()` | Fades out timer, hides proposal icons, initializes and fades in voting_ui. |
| `_on_voting_completed()` | Stores winning card position, removes losing icons, routes to outcome scene by land type. |
| `toggle_cardbox()` | Tweens card carousel up/down, rescales board (0.5x open, 0.7x closed). |

`RoundManager` sequences rounds/turns — `start_round()` resets state and kicks off turns, `start_next_turn()` advances or triggers deliberation when all 4 are done. `TurnManager` just bridges turns to the proposal system.

---

### `discussion_ui.gd` / `DiscussionTimer.gd` — Discussion Phase

2-minute timed deliberation, emits `discussion_ended`. References injected via `initialize()`. Creates overlay buttons over board icons for previewing proposals. Players can click a proposal to preview it, then optionally edit its position (unlock → re-drag → validate/rubber-band).

| Function | Description |
|----------|-------------|
| `initialize(...)` | Injects shared refs (top_text, proposal_detail, metrics_table, grid_scene, board_icons, buttons, timer). |
| `start()` | Locks all board icons, starts timer, creates preview overlays. |
| `_on_discussion_preview_pressed(card_data, role_key)` | Shows proposal detail and metric preview; reveals Edit Position button. |
| `_on_edit_position_pressed()` | Unlocks board icon for re-dragging, repositions buttons, removes overlays. |
| `_confirm_position_edit()` | Validates new position, re-locks icon, restores layout. |
| `_cancel_position_edit()` | Rubber-bands icon back to original position, re-locks. |
| `_on_discussion_timer_ended()` | Cancels any in-progress edit, cleans up, emits `discussion_ended`. |

`DiscussionTimer` is a countdown (default 120s), emits `timer_ended` / `timer_ended_early`. Pulses and turns red in last 10s.

---

### `voting_ui.gd` — Voting Phase

Vote buttons positioned over board icons. Each player picks a project and casts a vote. Community Leader's ability gives an extra vote. Ties resolved randomly. Emits `voting_completed`.

| Function | Description |
|----------|-------------|
| `initialize(...)` | Injects shared refs, builds vote buttons at board icon positions. |
| `choose_player(role)` | Sets active voter, shows goal/ability text, enables buttons. |
| `choose_option(project)` | Records selection, shows card preview and metric preview. |
| `_on_cast_vote_pressed()` | Records vote (Community Leader: extra vote if ability used), spawns vote icon, checks if all voted. |
| `all_voted()` | Finds winner by count, detects ties, shows result or tiebreaker. |
| `_store_winning_card_data(winner_key)` | Applies ability effects (Environmentalist 2× env, Green Economist ½ cost), sets veto eligibility, stores in Global. |

---

### Grid & Board — `GridScene.gd`, `GridManager.gd`, `BoardIcon.gd`, `CardDragController.gd`

`GridScene` is the board wrapper — re-spawns previous rounds' winners, has `spawn_card()`, `is_card_placement_valid()`, `get_land_type()`, `remove_last_card()`.

`GridManager` is the core grid logic. Land types: BG=1, Corp=2, Local=3, Abandoned=4. Tile size 128px.

| Function | Description |
|----------|-------------|
| `initialize_grid_globals()` | On round 1, counts cells per land type into `Global.open_*_tiles`. |
| `get_layers_under_card(card)` | Returns all TileMapLayers under the card's full grid footprint. |
| `is_card_placement_valid(layers, card_icon, card_data)` | Validates: single non-background layer, Floodplain river rules, all cells same layer, no collision. |
| `snap_to_layer_grid(layer, card)` | Snaps card to nearest tile center (offsets for even-dimension cards). |
| `get_land_type(layers)` | Returns `land_type` metadata of the single layer, or -1 if ambiguous. |

`BoardIcon` is a placed card on the board — `grid_size: Vector2i`, `locked: bool`, `TILE_SIZE = 128`. `set_card_for_grid()` scales sprite and collision shape to fit.

`CardDragController` handles drag-and-drop with snap feedback. Raycasts for unlocked BoardIcons, tints green/red during drag, rubber-bands back on invalid drop.

---

### Card Data — `LandOptionCardData.gd`, `EventCardData.gd`

Pure Resource classes, no functions.

**LandOptionCardData**: `name`, `description`, `image`, `env`, `comm`, `econ`, `land_value`, `grid_size`, `cost`, `protection`, `per_round_env/comm/econ`.

**EventCardData**: `name`, `description`, `image`, `icon_index`, and 3 tiers of effects (0/1/2+ protections) — env, comm, econ, land_value, money per tier.

### Card UI — `ProposalDetailCard.gd`, `LandOptionCard.gd`, `EventCard.gd`

**ProposalDetailCard** — popup detail view. `populate(card_data)` fills fields.

**LandOptionCard** — in-game card with flip. First click spawns a BoardIcon on the grid.

**EventCard** — event display, shows metric rows for non-zero values across protection tiers.

---

### `MetricsTable.gd` — Metrics Display

Full/compact modes, animated updates, card preview overlays. Listens to `Global.metrics_changed`. Progress bars use red→yellow→green gradient with marker lines at goal positions.

| Function | Description |
|----------|-------------|
| `update_all_metrics(...)` | Updates all labels, bars, and colors. |
| `animate_metric_change(metric_name, new_value, duration)` | Tweens a metric to a new value over time. |
| `show_preview(card_data)` / `clear_preview()` | Shows projected values with colored deltas, or restores to real values. |
| `set_compact_mode(compact)` | Toggles between full panel and narrow 80×220px strip. |

---

### `events/EventScene.gd` — Event System

Loads all EventCardData from `assets/cards/event_cards/data/`. Goes through: Start → Shuffle (4s) → Reveal → Effects (3 protection-tier panels).

| Function | Description |
|----------|-------------|
| `_on_MainTimer_timeout()` | Picks final event, calculates protection count, transitions to reveal. |
| `_calculate_protection()` | Counts placed cards whose `protection` matches event name (case-insensitive). |
| `_effects_for_level(level)` | Returns `[env, econ, comm, lv, fund]` for protection level 0/1/2. |
| `_populate_effect_panels()` | Fills all 3 panels, highlights the active tier. |
| `_on_EffectsNextButton_pressed()` | Stores event snapshot in Global, applies effects, loads Summary. |

---

### `summary.gd` — Round Summary

3-column layout:
1. **Card Effects** — winning card's metrics, plus a Passives subsection (per-round effects from all previously placed cards)
2. **Event Effects** — from the random event
3. **Land Effects** — unused Corp tiles (econ-1/env-1/comm-1 each), unused Local tiles (econ+1/env-1/lv+1 each)

Also resets ability-modified values (halve_cost, double_environment) after applying. Shows End button instead of Next Round if it's round 4 or fund < 5.

---

### Outcome Scenes — `won.gd`, `RollToNegotiate.gd`, `local_farmer_veto.gd`

**won.gd** — change text per card type, then → EventScene.

**RollToNegotiate.gd** — Corp land negotiation. Animates 2d6, checks `roll + votes ≥ 8`. Fail removes the card, success → Won.

**local_farmer_veto.gd** — veto nullifies card and goes straight to EventScene; allow → Won.

### `end.gd` — Game End

Checks all metric goals for win/lose. Shows crown badges for roles that hit their individual goal. `playAgain()` resets everything → MainMenu.

---

### Pre-Game Scenes

**MainMenu** — Start Game / How To Play / Quit.

**exposition.gd** — 3-page story intro, then → `roles-lvairus.tscn`.

**roles_lvairus.gd** — Rolls through all 24 permutations with animation, assigns lowercase keys to `Global.player1..4`, shows info popups on click, then → `start.tscn`.

**start.gd** — round start screen. Animated entrance with staggered fade-ins. Each metric row has a two-zone progress bar (✓ at base goal 75, ♛ at role goal 150). Hover cards show goal info, player number, ability status. Then → `GameScene.tscn`.

**description.gd** / **chosen.gd** — legacy scenes, not in current flow. Use capitalized keys and old goal values (125/175).

**objective.gd** / **details.gd** — objective display, back-nav to start.

### Tutorial — `how_to.gd`, `ui_how_to.gd`

**how_to.gd** — hub with 7 topic panels. Links to UIHowTo and MainMenu.

**ui_how_to.gd** — 14-page walkthrough, pages 8–11 show a ProjectCardScene overlay. Has a link to the Google Doc rulebook.

**project_card_scene.gd** — card detail for tutorial with preset Parks and Stormwater Basin examples.

---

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
