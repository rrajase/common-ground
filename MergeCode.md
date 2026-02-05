# Merge Code: vibhu branch changes vs dev

This document details the two recent commits on the `vibhu` branch, how they differ from `dev`, and how functionality from the reference scenes (`GameScreen-rrajase.tscn`, `GameScreen-mmirabelli.tscn`, and `Voting.tscn`) was adapted and combined into the current unified implementation.

---

## Commits

| # | Hash | Message |
|---|------|---------|
| 1 | `b4e1fa1` | update voting screen to be a subscene of gamescreen and transition from discussion |
| 2 | `a9fc121` | Connect the main menu to proposal to discussion to voting to summary. Track game history in globals |

---

## High-Level Summary

On `dev`, the game flow was fragmented across separate standalone scenes with no connected pipeline. Each teammate had a different GameScreen variant (`GameScreen-rrajase.tscn`, `GameScreen-mmirabelli.tscn`) and the Voting scene (`Voting.tscn`) was its own top-level scene with hardcoded project options. These two commits unify everything into a single `GameScreen.tscn` with a complete flow:

**Start Screen -> GameScreen (Proposal -> Discussion -> Voting) -> Summary -> next round**

---

## What Was Adapted From Each Source

### From `GameScreen-rrajase.tscn` / `GameScreenRR.gd`

Rrajase's scene had the **ProjectCard** (the nice card design with metric icons, shadows, colored borders) and **Finalize Proposal / Cancel buttons** on the right side of the screen. Key things taken:

- **ProjectCard visual design**: The `cardBase` panel with styled metric boxes (env/comm/econ/land), picture frame, cost circle, protection tag, and description. This replaced the simpler `ProposalDetailCard.tscn` that was on dev.
- **Button placement**: Finalize Proposal and Cancel buttons anchored to the right-center of the Background panel (`anchor_left=1.0, anchor_top=0.5`), with offsets `(-307, 40, -50, 99)` and `(-307, 112, -50, 171)`. These are now separate `FinalizeButton` and `CancelButton` nodes on `Background` in `GameScreen.tscn`.
- **Show/hide pattern**: `GameScreenRR.gd` toggled `projectCard.visible`, `finalizeButton.visible`, and `cancelButton.visible` together. The same pattern is now in `GameScreen.gd` — when a mini card is pressed, all three show; on cancel/finalize, all three hide.
- **Card box tweening**: The basic open/close tween for the bottom card carousel (sliding up/down).

### From `GameScreen-mmirabelli.tscn`

Mmirabelli's scene had the **metrics table** with toggle collapse, the **discussion timer**, and the overall layout structure:

- **Metrics table + toggle button**: The collapsible metrics panel on the right side with the `>` toggle button that slides it in/out with `Tween.TRANS_BACK` easing. Compact mode shrinks to just icons+values.
- **Discussion timer**: The `DiscussionTimer` scene instance placed below the metrics box, with `timer_ended` and `timer_ended_early` signals.
- **Top textbox**: The shared header panel at the top of the screen with `top_text` label, `next_button`, and `summary_button` — reused across proposal, discussion, and voting phases.
- **Grid with Node2D anchor**: `GridAnchor` as a `Node2D` parent for `GridScene`, using scale-based tweening when the card box opens/closes.

### From `Voting.tscn` / `voting.gd`

The standalone Voting scene was **converted into a subscene** (`VotingUI.tscn` / `voting_ui.gd`) embedded within `GameScreen.tscn`. Key adaptations:

- **No longer a standalone scene**: On dev, `_on_discussion_timer_ended()` did `get_tree().change_scene_to_file("res://scenes/Voting.tscn")`. Now it transitions in-place by fading out the discussion timer and fading in the VotingUI overlay.
- **Shared textbox nodes**: The old `voting.gd` accessed its own `$Background/textbox/top_text`, `$Background/textbox/next_button`, etc. The new `voting_ui.gd` receives these as **injected references** via `initialize(p_top_text, p_next_button, p_summary_button, ...)` so it shares the same top textbox panel with the rest of GameScreen.
- **Dynamic option buttons**: The old voting had hardcoded options (`Basin`, `Facility`, `Rangeland`, `Wetland`). The new `voting_ui.gd` dynamically creates option buttons from `Global.proposals` — whatever cards were actually proposed that round. Buttons are positioned to overlay where each player's board icon was placed on the grid.
- **Proposal data tracking**: Instead of just a string name, each vote option shows `"Card Name (Role Name)"` and the winner's `LandOptionCardData` is stored in `Global.winning_card_data` for the summary screen.
- **Signal-based completion**: `voting_ui.gd` emits `voting_completed` when done, which `GameScreen.gd` listens to in order to transition to the Summary scene. The old `voting.gd` called `change_scene_to_file` directly.

---

## Detailed File Changes

### Game Flow & State Management

#### `scripts/global.gd`

New global state for the round-based pipeline:

| Variable | Purpose |
|----------|---------|
| `MAX_ROUNDS` | Constant = 4 |
| `current_round` | Tracks which round we're on (1-indexed) |
| `proposals` | Array of `{ card_data, role_key, role_name }` — populated during proposal phase |
| `winning_card_data` | The `LandOptionCardData` that won the vote |
| `placed_cards` | Persisted across rounds — array of `{ card_data, local_position }` for winning placements |

Also zeroed out initial metric values (were hardcoded to 20/30/50) and updated goals to 25/25/25/60.

#### `scripts/GameManager.gd`

Simplified from a complex round-loop manager to a thin starter. Removed manual round counting (now in `Global.current_round`), removed commented-out round summary UI code. Just calls `round_manager.start_round(Global.current_round)`.

#### `scripts/RoundManager.gd`

- Now calls `turn_manager.start_turn(player, current_player_index)` with the index so GameScreen can highlight the correct player icon.
- Clears `Global.proposals` at round start.
- `start_deliberation()` calls `game_screen.start_deliberation()` instead of jumping to a separate voting scene.

#### `scripts/TurnManager.gd`

Expanded from a stub to full turn management:

- Stores `current_player` and `current_player_index`.
- Calls `game_screen.start_proposal_phase(player_name, player_index)`.
- Connects to `game_screen.proposal_finalized` (one-shot) to know when the player has finalized.
- Appends the proposal to `Global.proposals` with card_data, role_key, and role_name.
- Calls `get_parent().turn_finished()` to advance to the next player.

#### `scripts/summary.gd`

Replaced the hardcoded card-name-to-resource lookup with direct use of `Global.winning_card_data`. Now applies per-round effects from ALL previously placed cards and one-time effects from the current winner. Advances `Global.current_round` and checks for game-over.

#### `scripts/start.gd`

Uses dynamic goal values from Global instead of hardcoded `/25`, `/60`. Scene transition targets `GameScene.tscn` (the wrapper) instead of `GameScreen.tscn` directly.

### GameScreen (The Unified Scene)

#### `scenes/GameScreen.tscn`

Key structural changes vs dev:

- **ProposalDetailCard**: Replaced the old `ProposalDetailCard.tscn` instance with a `ProjectCard.tscn` instance (named `ProposalDetailCard` for code compatibility). Script overridden to `ProposalDetailCard.gd`. Positioned at `(42, 130)` with `scale = (0.75, 0.75)` to match the old card footprint. Test buttons (`basinButton`, `parkButton`) hidden.
- **FinalizeButton & CancelButton**: New `Button` nodes on `Background`, anchored right-center (from `GameScreen-rrajase.tscn` layout). Initially hidden, shown during proposal selection.
- **VotingUI**: Added as a child of the root `GameScreen2` node (not Background), so it overlays the full screen. `mouse_filter = 2` (MOUSE_FILTER_IGNORE) to pass through clicks.
- **Picture override on ProjectCard**: The `picture` TextureRect inside the card instance is overridden to use anchor-based layout filling the frame with 4px padding, `expand_mode = 1`, `stretch_mode = 5` — matching how the old ProposalDetailCard displayed images.

#### `scripts/GameScreen.gd`

This is where all the functionality converges. New additions vs dev:

**New references:**
- `proposal_detail: Node2D` — the ProjectCard instance
- `finalize_button`, `cancel_button` — the right-side buttons
- `voting_ui`, `top_text`, `next_button_voting`, `summary_button` — voting/textbox
- `cardbox_players` — player icons in cardbox (for highlighting)
- `grid_scene` — for spawning/removing board icons

**Proposal Phase** (`start_proposal_phase`, `_on_mini_card_pressed`, `_on_finalize_pressed`, `_on_cancel_pressed`):
- Shows player name in top text, highlights their icon with scale animation
- On mini card press: populates ProjectCard, shows it + buttons, spawns board icon on grid, closes cardbox
- Finalize: validates grid placement, stores board icon reference in `proposal_board_icons`, emits `proposal_finalized`
- Cancel: hides card + buttons, removes board icon, reopens cardbox

**MiniProjectCard population** (in `_ready`):
- Iterates `card_resources` and populates each MiniProjectCard's name, cost, and image
- Uses `_set_mouse_passthrough()` to make card children ignore mouse so the Button root receives clicks

**Discussion Phase** (`start_deliberation`):
- Closes cardbox, sets `discussion_active = true`, shows "It's time to discuss!" text, starts timer

**Voting Transition** (`_on_discussion_timer_ended`):
- Sets `voting_active = true`, disables cardbox tab
- Tweens: slides cardbox offscreen, fades out discussion timer
- Callback: hides timer, hides player icons, hides proposal board icons, initializes VotingUI with shared textbox nodes and board icon positions, fades VotingUI in

**Voting Completion** (`_on_voting_completed`):
- Finds winning role_key, stores winner's grid position in `Global.placed_cards`
- Removes losing cards from grid
- Transitions to Summary scene

**Cardbox locking**: `_on_card_box_tab_pressed` now returns early if `voting_active` or `discussion_active`, preventing the cardbox from opening during those phases.

### Voting UI (The Refactored Subscene)

#### `scenes/VotingUI.tscn`

A new lightweight scene containing:
- `player_box` — 4 role buttons (Comm, Envi, Econ, Farm) with player icons
- `option_buttons` — empty Control container; buttons created dynamically at runtime
- `cast_vote_text` — Use Ability checkbox, Cast Vote button, selection label, goal/ability label

No Background or textbox — those are shared from GameScreen.

#### `scripts/voting_ui.gd`

Refactored from `voting.gd` with these key differences:

| Aspect | Old (`voting.gd`) | New (`voting_ui.gd`) |
|--------|-------------------|---------------------|
| Type | `extends Node2D` (standalone scene) | `extends Control` (subscene) |
| Options | Hardcoded `{Basin, Facility, Rangeland, Wetland}` | Dynamic from `Global.proposals` |
| UI refs | Direct `$Background/textbox/...` paths | Injected via `initialize()` |
| Option buttons | Static scene nodes | Created at runtime, positioned over grid icons |
| Winner storage | `Global.winner` (string) | `Global.winner` + `Global.winning_card_data` (resource) |
| Completion | `change_scene_to_file("summary.tscn")` | Emits `voting_completed` signal |
| Lifecycle | One-shot (scene loads fresh) | Reusable with `reset()` + `initialize()` |

### Card & Grid Changes

#### `scripts/LandOptionCardData.gd`

Added `grid_size: Vector2i = Vector2i(1, 1)` — allows cards to occupy multiple grid cells (e.g., 2x2).

#### Card `.tres` files (all 8)

- Updated images from placeholder `temp.svg` to actual art assets (`farm-veggies.PNG`, `basin-120x120.JPG`, etc.)
- Added `grid_size` where applicable (e.g., FloodplainRestoration = 2x2)

#### `scripts/BoardIcon.gd`

- Added `grid_size`, `locked`, and `TILE_SIZE` properties
- New `set_card_for_grid(texture, grid_size)` method that scales the sprite to fill `grid_size * 128` pixels and creates a matching collision shape
- `locked` cards (from previous rounds) can't be dragged

#### `scripts/CardDragController.gd`

- Passes `dragged_card` to `is_card_placement_valid()` for multi-cell validation
- Skips locked cards in `raycast_check_for_card()`

#### `scripts/GridManager.gd`

- `get_layers_under_card()` now checks every cell in the card's footprint (not just corners)
- `is_card_placement_valid()` verifies all cells of a multi-cell card are on the same valid layer
- `snap_to_layer_grid()` handles even-dimension offset (half-tile) for 2x2 cards

#### `scripts/GridScene.gd`

- `_ready()` re-spawns winning cards from `Global.placed_cards` (previous rounds) as locked icons
- `spawn_card()` accepts `grid_size` parameter
- New `is_card_placement_valid(card)` and `remove_last_card()` helper methods

#### `scripts/ProposalDetailCard.gd` (new)

Script for the ProjectCard instance used as the proposal detail view. `extends Node2D`, references nodes through `$cardBase/...` paths matching ProjectCard's structure. Has `populate(card_data)` to fill all fields and `current_card_data` for GameScreen to read when finalizing.

#### `scenes/MiniProjectCard.tscn`

Fixed the image display: TextureRect now uses anchor-based layout (`anchors_preset = 15`) filling the pictureBox with 4px padding, `expand_mode = 1` (ignore size), `stretch_mode = 5` (keep aspect covered). Previously used a broken center-anchor + scale hack that didn't display images correctly.

---

## Flow Diagram

```
Start Screen
    |
    v
GameScene.tscn (wrapper)
    |
    v
GameScreen.tscn
    |
    +-- GameManager._ready() -> RoundManager.start_round()
    |
    +-- For each player (TurnManager):
    |       |
    |       +-- GameScreen.start_proposal_phase()
    |       |     - Shows player name, highlights icon
    |       |     - Opens cardbox carousel
    |       |
    |       +-- Player clicks MiniProjectCard
    |       |     - ProjectCard detail + buttons appear
    |       |     - Board icon spawns on grid (draggable)
    |       |
    |       +-- Player clicks Finalize / Cancel
    |             - Finalize: stores proposal, advances turn
    |             - Cancel: removes icon, reopens cardbox
    |
    +-- All players done -> RoundManager.start_deliberation()
    |       |
    |       +-- GameScreen.start_deliberation()
    |             - Shows "It's time to discuss!"
    |             - Starts countdown timer
    |
    +-- Timer ends -> GameScreen._on_discussion_timer_ended()
    |       |
    |       +-- Fades out timer, fades in VotingUI
    |             - Dynamic option buttons over grid icons
    |             - Each player picks a role, votes
    |             - Handles ties with random tiebreaker
    |
    +-- Voting done -> GameScreen._on_voting_completed()
            |
            +-- Stores winner in Global.placed_cards
            +-- Removes losing cards from grid
            +-- Transitions to Summary scene
                    |
                    +-- Applies metric effects
                    +-- Advances round or game over
```
