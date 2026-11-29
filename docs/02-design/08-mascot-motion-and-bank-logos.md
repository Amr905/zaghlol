# 08 — Mascot Motion & Bank Logos

## 1. Captain Zaghlol motion (extends `04-design-system.md` §4)
Interactive preview: `motion/zaghlol-motion.html`, also published as the "Zaghlol Motion Lab" artifact. Captain Zaghlol is now a **vector rig traced from the original artwork** (`brand/zaghlol-mascot-rig.svg`, generator `mockups/source/trace_mascot.py`), so he keeps exactly the main character's look. The rig is cut into moving parts: thumbs-up wing, tail, brows, happy eyes, upper beak, lower beak/jaw and the white bump above the beak; the body, hood, coins and feet form the base. Extra expression layers (open eyes, sleepy eyes, closed beak) and props (detective hat, magnifier, glasses, pointer, sweat drop) switch on per state. There is no raster cut-out, so there is no white sticker edge.

**Always alive:** at rest he breathes, blinks every ~4 s and wags his tail.

**Production:** an illustrator refines the rig and imports it into **Rive** as one `ZaghlolAvatar` state machine. The state names below become its inputs. The same vector replaces the PNG mascot in the app icon and the screens.

| Moment | Pose | Trigger | Length | Status |
|---|---|---|---|---|
| Hello | tourGuide | First launch, setup, empty states, setup prompts | 1.6 s once | In spec (FR-MAS-01) |
| Proud coach | proud | BR-MAS-02 | 0.9 s once | In spec |
| Shocked | shocked | BR-MAS-01 | 1.1 s once | In spec |
| Detective | detective | BR-MAS-03 | 2 s once | In spec |
| Professor | professor | "Explain this chart" | 1.4 s once | In spec |
| Listening | listening | Microphone open | Loops while the mic is open | In spec |
| **Thinking** | coin + flipping coin + dots | Any wait > 1 s (chat answer, chart explanation) | Loops while waiting | **New — D-35** |
| **Reading messages** | detective + envelopes flying in + live count | Historical SMS scan / card re-scan | Loops while the scan runs | **New — D-35** |
| **Counting coins** | coin + coins dropping | Statement import, backup, restore | Loops while the job runs | **New — D-35** |
| **Saved!** | proud hop + confetti | After saving a transaction, voice entry or budget | 0.9 s once | **New — D-35** |
| **Payday** | proud + coin rain | Salary detected | 1.6 s, once per payday | **New — D-35** |
| **Oops** | shocked tilt + cloud | Network error, unreadable file, failed scan | 1.4 s once | **New — D-35** |
| **Nothing yet** | sleepy breathing + Zzz | Empty lists, a card with no messages | Two breaths, then still | **New — D-35** |
| **Pull to refresh** | bird drops in from the top | Pulling down on Home or a list | Follows the finger | **New — D-35** |
| **Tap the bird** | hop + spin + a new funny line each time | User taps Zaghlol | 0.8 s | **New — D-35** |

**Rules:**
- **Length:** one-off reactions last 3 s or less. Looping moments loop only while real work runs.
- **One bird:** only one Zaghlol per screen.
- **Never in the way:** the bird never delays a result or covers a button.
- **Reduce motion:** with the OS setting or the app toggle (FR-MAS-03), every moment shows a still pose plus its line, with no confetti.
- **Copy:** all lines come from the copy deck (FR-MAS-02).

**Haptics (T-293, D-87; raised by T-300 because the first table was not felt, every beat is at least 70 %).** Each of four moments has a haptic pattern synced to its animation; code: `ZHaptics.play(ZHapticPattern)` in `app/lib/core/ui/z_haptics.dart`, which is the single source of the table below (`ZHaptics.timelineMs` returns the offsets so the animation can line up).

| Pattern | Used by | Beats: ms (strength, intensity %) |
|---|---|---|
| payday (~1.6 s) | Payday: coins land, bird pops at ~700 ms, soft double tap to finish | 0 (click 70), 140 (click 76), 260 (click 82), 360 (click 90), 450 (click 96), 700 (thud 100), 1300 (click 75), 1420 (tick 70) |
| saved | Saved! | 0 (click 90), 90 (click 100) |
| oops | Oops | 0 (thud 100), 140 (thud 100) |
| birdTap | Tap the bird | 0 (click 80) |

Rules: the app haptics setting silences everything; with reduce motion (OS or app toggle) only one light tick plays; Android honours the system touch-feedback switch; phones without a rich haptic motor fall back to plain impacts on the same beats.

**UI haptics by role (T-306, D-87; PO 2026-11-29: "vibration on all buttons, as suitable to best practices").** Policy (Apple HIG "Playing haptics", Material "Haptics"): a haptic confirms a deliberate action or a change of state; one feel per role, the same everywhere; never on scroll, plain navigation taps (list rows, links, back), every keystroke, or faster than ~80 ms; errors and destructive actions feel different from success; the haptics setting turns all of it off; with the OS touch feedback off it stays silent. Reduce motion does not mute these (they are feedback, not animation). Code: `ZHaptics.ui(ZUiHaptic)` in `app/lib/core/ui/z_haptics.dart`, same native channel and beat table as the patterns; the same role inside 80 ms plays once, and `confirm` / `error` share their debounce with the `saved` / `oops` patterns so a Save button and the saved toast never stack.

| Role (`ZUiHaptic`) | Where | Beats: ms (strength, intensity %) |
|---|---|---|
| `tap` | primary / gold / secondary / text buttons, the Add button, acting icon buttons, a bottom-bar tab change (not re-tapping the current tab), the clear (x) on a chip | 0 (click 70) |
| `selection` | chips, segmented controls, currency switcher, pickers, slider steps, category pick | 0 (tick 70) |
| `toggleOn` | switch / checkbox turned on, eye button hiding amounts | 0 (tick 75) |
| `toggleOff` | switch / checkbox turned off, eye button showing amounts | 0 (click 75) |
| `confirm` | the final Save / Submit / Done of a form (`ZButton(haptic: ZHaptic.medium)`) | the `saved` pattern |
| `warning` | tapping a destructive action (Delete, Remove, Sign out) and its dialog confirm (`ZButtonVariant.destructive`) | 0 (thud 90) |
| `error` | validation failure, blocked action | the `oops` pattern |
| `longPress` | long press that opens a menu or selection mode | 0 (click 85) |

A shared component's role is a fallback: `ZHaptics.withDefault` runs the handler and plays the component's role only if the handler played no `ui` / `play` haptic. A sync handler decides one frame later. A handler that returns a `Future` (`ZButton.onPressed` is `FutureOr<void> Function()`) is awaited: it plays the default after it completes (a medium Save plays `confirm` only after the write succeeded, once), plays `error` if it threw, and plays nothing extra if it played its own role. Handlers that catch their own failure must play `error` themselves, otherwise the default `confirm` would follow a failed save. A Save that is cancelled by the user plays `tap`. Buttons that only navigate (set budget, record exchange) use no `ZHaptic.medium`. `ZChip` does not tick when the chip is already selected.

Wired in shared widgets: `ZButton` (by variant; `ZHaptic.medium` = `confirm`, `ZHaptic.none` = silent; disabled or loading = nothing), `ZAddButton` and the bottom-bar tabs in `shell/app_shell.dart`, `ZChip` (and its clear x), `ZSegmentedControl` (a re-tap of the chosen segment is silent), `ZCurrencySwitcher` (through `ZChip`), `ZHideAmountsButton`, and `ZHaptics.onToggle` for every switch (on / off differ). The add-sheet tiles keep `tap`; the saved toast's Undo and extra action keep `tap`. `ZSheetBody` and list rows (`ZListRow`, `ZCard`) have no haptic by design. The old helpers `ZHaptics.light / selection / medium / fire` now play `tap` / `selection` / `tap` through `ui`, so existing call sites feel the same as new ones.

**Proposed change D-35 (needs product-owner approval):** add the nine "New" moments above as extra `ZaghlolAvatar` states. They are presentation only; no new data or logic.

## 2. Bank logos
- **Badge component:** a white rounded tile (40 dp in lists, 54 dp in the bank picker, 52 dp on card headers) showing the institution's **official logo file**, centred with 15% padding. The tile sits on surface with the standard soft shadow.
- **Fallback:** a monogram on a tint of the bank's brand colour (today's mockups). It is used when no logo is available or a logo fails to load.
- **Source of logo files:**
  - Shipped with the institution catalog (`institutions.md`) and updated by catalog sync.
  - SVG/PNG taken from each bank's official brand or press kit.
  - Never redrawn by us.
- **Gate:** using bank names and logos needs a trademark review before launch (NFR-LEGAL-04, OQ-09, R-10).
- **Mockups:** keep the monogram fallback until official files are supplied. Mockups can't contain a logo we redraw ourselves.
