# Nimbus — Product Requirements Document

**A quiet halo for the people who need you.**

| Field | Value |
| --- | --- |
| Product | **Nimbus** |
| Category | Party / raid unit frames |
| Platform | WoW Retail + Classic family (Era, TBC, Wrath, MoP Classic) |
| Primary input | Gamepad (Steam Deck, DualSense, Xbox, ConsolePort, native GamePad API) |
| Status | Draft v0.1 |
| Related | Spiritual sibling of [PallyCue](https://github.com/cfreemoser/PallyCue): glanceable, silent when healthy, no mouse required |

---

## 1. One-liner

Nimbus is a lightweight party and raid frame addon that treats **controller focus** as the primary targeting model and **visual calm** as the primary design constraint. The grid stays quiet. The unit that needs you — and the unit your cursor is on — get a luminous halo. Everything else recedes.

---

## 2. Why this exists

### 2.1 What HotSpot is

[HotSpot](https://www.curseforge.com/wow/addons/hotspot) is an ultra-light party/raid frame pack aimed at Mythic+, raids, and high-intensity healing. It is a compact Grid-style layout with the usual healer information:

- Party and raid frames that scale from 5 to 40
- Smart range fading
- Dispel warning strip
- Incoming heal prediction
- Priority aura tracking (Lifebloom, Atonement, Riptide, Echo, …)
- Combat-safe roster updates
- Class colors, role icons, death/offline, ready check, raid markers
- Drag / scale / lock and per-character profiles
- Explicit performance pitch: minimal CPU, no clutter

It is a **mouse healer's compact dashboard**. High information density. Small cells. Click or mouseover to act. The author even points keyboard users at PunchKey. Nothing in the product is designed around a stick, a D-pad, a TV, or a Steam Deck.

### 2.2 Where HotSpot (and most frames) fail for controller

| Mouse assumption | What actually happens on a pad |
| --- | --- |
| Pixel-hunt a 24px cell | Thumb cannot aim at that; TV/Deck viewing distance makes it worse |
| Mouseover macros | There is no hover unless you use a software cursor |
| Click-cast on the frame under the mouse | Heals must land on a **focus unit** independent of the harm target |
| Dense icon soup | Unreadable at 2–3 meters; every cell shouts equally |
| Tiny dispel strip / HoT boxes | Cannot be selected; easy to miss |
| Drag-to-position as the main UX | Fine, but not the product |
| ConsolePort raid cursor bolted onto Blizzard/HotSpot frames | Cursor works, but those frames were not built as CP nodes (density, chrome, mixed Blizzard frames) |

HotSpot's strengths — speed, lightness, “only what matters” — are the right instincts. The **interaction model** and **visual language** are wrong for pad play.

### 2.3 Opportunity

PallyCue already proved a design thesis for this user: *silent when healthy, one obvious action, Steam Deck / ConsolePort first, no assignment grid, no mouse-wheel.* Nimbus applies that thesis to group frames.

There is no well-known raid-frame addon whose **default** is:

1. A first-class focus cursor (not an overlay on someone else's frames)
2. A “jump to next hot unit” bind
3. Cells sized and styled for couch / Deck readability
4. A calm visual system where need is the only loud signal

Nimbus is that addon.

---

## 3. Name

**Nimbus** — a luminous cloud or halo around a figure.

| Name | Why |
| --- | --- |
| **Nimbus (recommended)** | Halo around the focused / needy unit. Soft, not aggressive. Unused on CurseForge. Short. Elegant. |
| Halo | Perfect metaphor, but taken (minimap button tray). |
| Glint | Beautiful, but taken (tooltip addon). |
| Lumen | Conflicts with LumenUI. |
| GroupCue | Suite name next to PallyCue. More functional than beautiful. Keep as a possible slash command family (`/nimbus`, `/nm`). |

Taglines to choose from:

- *A quiet halo for the people who need you.*
- *See who needs you. Land the heal. Never touch the mouse.*
- *Party frames, designed for a thumb.*

---

## 4. Target user

**Primary:** Healers who play with a controller — Steam Deck, living-room TV, ConsolePort, or native gamepad. Classic and Retail.

**Secondary:** DPS/tanks on pad who still want readable group frames (range, death, markers) without a healer HUD.

**Not primary:** Mouse healers who want VuhDo/Grid2 density and 12 click-cast binds per cell. They already have HotSpot, Grid2, Cell, VuhDo.

### Jobs to be done

1. Know **who** needs me without scanning 20 identical bars.
2. Move a **focus halo** onto that person with the D-pad or stick.
3. Press the same heal bind I always press; it hits the halo, not my harm target.
4. Snap to the next emergency (dispel, tank spike, missing HoT) without walking the cursor cell by cell.
5. Keep the screen calm so I can still see the world, bosses, and ConsolePort action rings.

---

## 5. Design principles

Borrowed from PallyCue, made specific to frames:

1. **Silent when healthy.** Full HP, in range, no dispel, HoTs up → the cell is almost furniture.
2. **One focus.** Exactly one unit wears the bright halo. That is who the next heal hits.
3. **Need is the only chroma.** Damage, dispels, missing priority auras, and death are the only reasons a cell gets loud.
4. **Thumb-sized, TV-readable.** Minimum cell size assumes Deck/1080p-from-couch, not 1440p mouse pixels.
5. **Spatial memory.** Roster order is stable. People do not jump around in combat. Groups are a grid you can learn with your thumb.
6. **Secure by default.** Heals on the focused unit must work in combat. No “please target first” fallback as the main path.
7. **Zero bloat.** No skinning engine, no WeakAuras replacement, no damage meters, no timeline sim. Frames, focus, need.
8. **Elegant, not skinned.** Fewer borders, no inset art, no class-icon wallpaper. Light, hairline, generous padding.

---

## 6. Product vision (experience)

You are in a +8 or a Kara heal assignment. The grid sits in the lower-left, slightly translucent. Twenty people look like twenty soft, dark pills with a thin class-colored edge and a short name.

Someone drops. Their pill fills with a dim red from the left. A second, softer **need glow** breathes on that cell.

You tap **right on the D-pad** twice. A white-gold **nimbus** slides onto them — not a chunky Blizzard highlight, a thin luminous ring with a short falloff. Your harm target (the boss) does not change.

You press **RT** (your heal). It lands on the nimbus unit.

A Magic debuff hits three people. Those three cells pulse a violet rim. You press **Jump to need**. The nimbus leaps to the closest dispellable unit in range. You press dispel. Jump again. Dispel. The rims die. The grid goes quiet.

If everyone is fine, Nimbus is almost invisible. That is the feature.

---

## 7. Controller interaction model

This is the product. The frames exist to serve it.

```mermaid
flowchart LR
  subgraph Input
    Dpad[D-pad / stick]
    Jump[Jump to need]
    Heal[Helpful action binds]
  end
  subgraph CP[ConsolePort raid cursor]
    Scan[Secure unit-frame scan]
    Node[Current node]
    Route[Reroute helpful actions]
  end
  subgraph Nimbus
    Grid[Discoverable unit pills]
    Halo[Focus halo on current node]
    Hot[Need ranking]
  end
  Dpad --> Node
  Grid --> Scan
  Scan --> Node
  Node --> Halo
  Node --> Route
  Route --> Heal
  Jump -->|select that Nimbus cell as CP node| Node
  Hot --> Jump
```

### 7.1 Two targets

| Channel | Purpose | How it is set |
| --- | --- | --- |
| **Harm / target** | Boss, kick, damage | Normal targeting, as today |
| **Raid cursor unit** | Who the next friendly spell hits | ConsolePort group cursor (D-pad / stick). Nimbus does not own this channel when CP is loaded. |

When ConsolePort is present, Nimbus **does not** invent a second focus unit. The halo is a skin on CP's current node (`ConsolePortRaidCursor`). CP already reroutes helpful actions onto that unit without stealing the harm target (`useroute`). Optional CP `usefocus` still belongs to the user — Nimbus never writes Blizzard `focus` unless they turned that on in CP.

### 7.2 Movement — ConsolePort group cursor (hard requirement)

**Nimbus never replaces, shadows, or rebinds ConsolePort's raid / group cursor.** That cursor is the movement product. Nimbus is the set of frames it walks.

ConsolePort (`ConsolePort/View/Cursors/Raid.lua` + `Controller/Securescan.lua`) works like this:

1. Recursively scans `UIParent` (or `scanContainers`) for **protected** frames.
2. A frame is a **unit node** if it has a `unit` attribute, is visible and on-screen (`GetRect`), has **no** `action` attribute, and is a real unit button (`OnClick == SecureUnitButton_OnClick` **or** LeftButton `type` is `target`).
3. Navigation is **spatial**: D-pad/stick picks the next drawn node in that direction, not roster index.
4. The cursor widget anchors to the selected node's center, stores the unit, and **reroutes helpful action buttons** onto it. Harmful buttons stay on the harm target.

Nimbus cells must be first-class CP nodes. Compatibility is binary: if CP's cursor cannot land on every visible Nimbus cell, the build is broken.

| Contract | Nimbus must |
| --- | --- |
| Secure unit button | Each cell is `protected`, inherits `SecureUnitButtonTemplate` (or equivalent `OnClick = SecureUnitButton_OnClick`) |
| `unit` attribute | Always a real unit id (`player`, `partyN`, `raidN`, `pet`…). Never a name. Updated on roster change **out of combat**; stable in combat |
| No `action` attribute | Cells are units, not action buttons — otherwise CP classifies them as bars |
| Visible + laid out | Hidden, `alpha 0` with `Hide()`, or off-screen cells are skipped. Empty roster slots are hidden, not blank placeholders |
| Spatial grid | Cell positions on screen **are** the D-pad map. Stable order, even padding, no overlapping hit rects, no cells stacked on Blizzard frames |
| One node per unit | Exactly one discoverable button per unit. Decorations (sockets, names, glow) are **non-protected children** so CP does not index them as extra nodes |
| Do not steal input | No Nimbus binding on the keys CP uses to move the raid cursor. No second secure header that `SetBindingClick`s those buttons |
| Do not double-highlight | When CP is loaded, hide or mute CP's default cursor art if we paint our own nimbus **or** let CP's cursor be the ring and keep Nimbus chrome quiet. Never both at full intensity |
| Hide Blizzard frames for real | Compact party/raid must be hidden such that CP's scan **does not** still collect them. Otherwise the cursor will hop between Nimbus and leftover Blizzard cells |
| Scan refresh | Creating/showing/hiding the grid (and roster changes OOC) must leave frames in a state CP's `GROUP_ROSTER_UPDATE` / `ADDON_LOADED` scan will see. Prefer existing CP scan events over a private cache |
| Pets | Off by default. If enabled, they are normal CP nodes in a dedicated row — never overlapping player cells |
| Jump to need | Must **select the existing Nimbus cell** so CP's cursor, reroute, and unit-exists driver all follow. Must not teleport a parallel Nimbus halo |

**Fallback only when ConsolePort is not loaded:** Nimbus may ship a thin native GamePad cursor that mimics CP's spatial move (D-pad, skip hidden, one unit). The moment CP is detected, that fallback is disabled. Two cursors at once is a defect.

**Acceptance for 7.2:** With ConsolePort's raid cursor enabled and Nimbus showing, every D-pad direction walks only Nimbus cells, helpful heals hit the highlighted unit, the boss target does not change, and no Blizzard/ElvUI leftover frame is in the path.

### 7.3 Jump to need

A single bind **in addition to** CP's directional move — it does not replace the D-pad. Ranking (highest first), all must be friendly, healable, and preferably in range:

1. Dispels you can actually dispel right now
2. Dead with a combat res available (optional)
3. Lowest incoming-adjusted HP below a threshold (default 85%)
4. Missing your priority HoT / beacon / atonement
5. Incoming tank spike (large recent damage)

Tie-break: current group, then **on-screen distance** from the current CP node (same spatial language as the raid cursor).

Apply path: resolve to that unit's **Nimbus frame**, then move CP's cursor onto it (secure click / node select compatible with `ConsolePortRaidCursor`). Ranking may be insecure; the apply must land on a pre-registered `raidN` button. If CP is absent, the fallback cursor selects that cell.

If nobody is “hot,” Jump does nothing (no wrap to full HP). A tiny haptic/sound tick can confirm a snap.

### 7.4 Casting

When ConsolePort is loaded, **CP already does this.** Helpful action buttons are rerouted to the cursor unit. Nimbus must not fight that (`checkselfcast` / `unit` attributes on the user's bars belong to CP while the cursor is on).

Nimbus still:

- Exposes each cell as a secure unit button so CP (and Clique, and `/click`) can target it.
- Does **not** require Clique.
- Does **not** wrap the user's heal binds in a second `@nimbusunit` layer while CP `useroute` is active.
- Keeps self-cast modifiers working when the cursor is on you (CP's reroute already clears `checkselfcast` while routing — do not re-enable it behind CP's back).

### 7.5 ConsolePort and native GamePad

| Stack | Who moves | Who paints | Who routes heals |
| --- | --- | --- | --- |
| **ConsolePort (required path)** | CP raid cursor | Nimbus halo on CP's current node | CP `useroute` |
| **Native GamePad, no CP** | Nimbus fallback cursor | Same halo | Nimbus `@unit` on the focused cell |
| **Keyboard/mouse** | Click a cell (also a valid CP node) | Halo | Same as above |

**Rules:**

1. Never require ConsolePort to show frames.
2. When ConsolePort **is** loaded, be 100% compatible with the group cursor — no fork, no overlay cursor, no stolen D-pad.
3. Optional: a CP setting note in `/nimbus` (“use ConsolePort raid cursor; Nimbus will follow it”) and a link to toggle CP's cursor, not a Nimbus reimplementation.

---

## 8. Visual design language

HotSpot is compact and utilitarian. Nimbus is **sparse and luminous**.

### 8.1 Form

- Cells are **pills / rounded rects**, not sharp Grid boxes.
- Health is a **left-to-right fill** of the whole cell at low opacity. No inner bar chrome, no background texture pack.
- Class color is a **1px hairline** and a 8–12% wash, not a neon fill.
- Name: truncated, small, medium weight. Optional: hide names in raid (role mark + class hairline only).
- Role: a tiny tick (tank / heal / dps), not a full Blizzard role icon.
- Absorb / incoming heal: a lighter overlay on the same fill, not a second bar.
- Power: off by default. Healers who need mana on others can enable a 2px bottom hairline.

### 8.2 The nimbus (focus)

The ring is painted on **whichever cell ConsolePort's raid cursor currently owns**. Nimbus does not move it; CP does.

- Thin ring, outside the cell, 2–3px, additive, warm white with a class-tinted inner edge.
- Short animated settle (120–180ms ease-out) when CP selects a new node. No bounce, no spin.
- Slight scale of the focused cell (+4%) so the thumb has a tactile “this one.”
- If the focused unit is out of range, the ring desaturates to steel blue (same language as PallyCue's range color).
- If both CP's default cursor pulse and the nimbus ring would show, mute one. Default: keep Nimbus, hide CP's art, **leave CP's input and reroute untouched**.

### 8.3 Need glow (hot units)

Distinct from the focus ring so you can see “who is dying” and “who I will hit” at once:

| State | Treatment |
| --- | --- |
| Healthy | ~25% opacity, no glow |
| Damaged | Fill only |
| Critical HP | Soft red breath on the fill |
| Dispel | Violet rim pulse on the **whole cell**, not a 4px strip |
| Missing priority aura | Empty socket (small hollow dot) — presence is a filled dot |
| Dead | Desaturated, crossed by a single hairline, no skull spam |
| Offline / FD | Dim + small status glyph |
| Out of range | Whole cell faded, not just the name |

Maximum two extra ornaments per cell: **aura sockets** (up to 3) and **one raid marker**. No buff farm.

### 8.4 Motion

- HP fill is smoothed (short lerp) so 40-man updates do not shimmer.
- Halo movement is the only “delight” animation.
- Dispel pulse is the only urgent loop. It stops the moment the aura is gone.
- Respect `UIParent` scale and reduced-motion style: if the user disables animation, rings cut, they do not tween.

### 8.5 Layout presets

| Preset | Use |
| --- | --- |
| **Party** | 5 large pills, horizontal or 2+3 |
| **Arena** | 3, extra large |
| **Raid 10/20** | 2–4 groups, comfortable padding |
| **Raid 25/40** | Tighter but still above HotSpot density; names optional |
| **Deck** | Larger type, higher contrast, fewer aura sockets |

Default position: lower-left, clear of ConsolePort rings and PallyCue's default offset.

---

## 9. Feature set

### 9.1 MVP (must ship)

- Party + raid frames, combat-safe roster (no mid-combat reshuffle)
- Health, absorbs, incoming heals
- Class hairline + optional names + role tick
- Range fade using a configurable friendly spell
- Death / ghost / offline
- Dispelable debuff as whole-cell pulse, filtered to **what this player can dispel**
- 1–3 priority aura sockets, class-aware defaults (see 9.3)
- Focus halo that **follows ConsolePort's raid cursor** (fallback cursor only if CP is absent)
- Every cell is a CP-discoverable secure unit button (`unit`, protected, no `action`)
- Jump to need selects that cell so CP's cursor and heal reroute follow
- Drag, scale, lock
- `/nimbus` setup: layout, scale, jump rules, sockets, show solo, hide Blizzard party/raid
- Per-character DB with Copy-from-other-character
- Hide Blizzard compact party/raid when Nimbus is shown

### 9.2 v1.1

- Ready check, raid markers, incoming res, summon
- Threat / tank aggro tick (off by default, same idea as PallyCue's tank aggro)
- Pet row
- Profile export/import (string)
- Native GamePad binding presets for Deck / DualSense / Xbox (no-CP fallback only)
- Optional mute of CP's default cursor pulse so only the Nimbus ring shows — still CP-owned movement
- Optional write-to-Blizzard-focus
- Click-cast helper for mouse users (not advertised as the point)

### 9.3 Priority aura defaults (class-aware)

HotSpot tracks “key effects like Lifebloom, Atonement, Riptide, Echo.” Nimbus does the same, but **only your job**, as sockets:

| Spec family | Socket defaults |
| --- | --- |
| Resto Druid | Lifebloom, Rejuv, Regrowth / Wild Growth |
| Disc Priest | Atonement, Atonement (tank), Weakened Soul / PW:S |
| Holy Priest | Renew, PoH/Serenity marker |
| Resto Shaman | Riptide, Earth Shield |
| Mistweaver | Renewing Mist, Enveloping |
| Pres Evoker | Echo, Reversion, Lifebind |
| Holy Paladin | Beacon, Forbearance |
| Classic Paladin | Beacon (Wrath), Freedom / Sac as optional |
| Other / DPS | Empty; user can pin 1 buff they care about |

Sockets are **presence**, not a WeakAuras icon. Filled = up. Hollow = missing on a unit you usually keep it on (tanks / assigned). Timer text only on the focused cell, never on all 40.

### 9.4 Explicit non-goals

- Not a VuhDo/Cell replacement for mouse click-cast power users
- Not a cooldown manager, interrupt tracker, or boss mod
- Not a unit-frame suite (player/target/totems/boss frames out of scope)
- Not Masque / shared media skinning in MVP
- Not a damage meter or death recap
- Not automatic healing (no “cast the right spell for me” — that is PallyCue's job for blessings, not live healing)
- Not Pixel-perfect raid assignment boards
- **Not a second raid cursor.** ConsolePort already has one. Nimbus must not ship a competing D-pad walker while CP is loaded.

---

## 10. Information architecture (what a cell may show)

From always-on to opt-in:

1. Fill (health + incoming + absorb)
2. Class hairline
3. Focus nimbus / need glow / dispel pulse
4. Name or initials
5. Role tick
6. Aura sockets (max 3)
7. Raid marker
8. Status glyph (DC, dead, feign)
9. Power hairline (off)
10. External/defensive (off; one extra socket if enabled)

If it is not on this list, it does not go on the cell.

---

## 11. Setup UX

Match PallyCue: **one panel, not an options monster.**

- `/nimbus` or `/nm` toggles a compact setup frame.
- `/nm reset` recenters.
- `/nm lock` toggles drag.
- Live preview: moving ConsolePort's raid cursor in setup still drives the halo.
- Sections: Layout, Focus, Jump, Auras, Visibility, Profiles.
- **Show HUD** equivalent: frames can hide out of group; in group they stay. A “dim when healthy” slider is the PallyCue hide-if-healthy analog — never hide the grid in combat, only dim it.

---

## 12. Technical notes (for later implementation)

- **Secure cells (CP contract):** each cell is a protected `SecureUnitButtonTemplate` with `unit` set to `player`/`partyN`/`raidN`, LeftButton `type` = `target` (or stock unit-button OnClick), **no** `action` attribute. Glow/sockets/name are unprotected children so Securescan does not index them. See 7.2.
- **Cursor:** do not implement a Nimbus `SetBindingClick` walker while `ConsolePortRaidCursor` exists. Follow `curnode` / `CURSOR_UNIT`. Jump-to-need must select that frame so CP's `PostNodeSelect` reroutes heals.
- **Jump to need in combat:** ranking can be insecurely computed, but the *apply* must land on an already-registered unit id (`raid12`), not a name.
- **Roster:** snapshot group composition; apply visual updates every 50–100ms coalesced (PallyCue uses 0.5s for buffs; heals need faster HP). Aura/dispel on `UNIT_AURA`. HP on `UNIT_HEALTH` with a throttle.
- **Performance budget:** stay in HotSpot's league. No per-frame texture atlases, no 40 status bars with 6 children each if a single status bar + 2 textures will do.
- **Dependencies:** none required. Optional soft detect for ConsolePort, LibClassicDurations on Era if dispels/HoTs need it.
- **Hide Blizzard frames:** `CompactRaidFrameManager` / party frames, Classic and Retail paths — hidden hard enough that CP's scan does not still collect them.
- **Packaging:** same CurseForge tag pipeline as PallyCue (`.pkgmeta`, toc per flavor).

---

## 13. Success criteria

A healer on a Steam Deck can:

1. Install Nimbus + ConsolePort, enable CP's raid cursor, hide Blizzard raid frames, and heal a dungeon **without a mouse**. D-pad walks only Nimbus cells; existing CP heal routing still works.
2. Identify a dispel and a tank spike in under 300ms of visual search (halo + pulse, not icon hunting).
3. Leave the grid ignored during a healthy stretch — no visual chatter.
4. Run a 25-man raid without frame stutter beyond the rest of a typical ConsolePort setup.

Qualitative: screenshots should look closer to a **designed HUD** than to Grid. If it could be mistaken for HotSpot at a glance, the visual work is not done.

---

## 14. Competitive frame

| Addon | Strength | Gap Nimbus fills |
| --- | --- | --- |
| **HotSpot** | Light, compact, healer info | Mouse density, no focus model, utilitarian look |
| **Cell / Grid2 / VuhDo** | Deep click-cast, auras | Mouse-first, options-heavy, ugly-by-default |
| **Blizzard compact + ConsolePort cursor** | Cursor already works on pad | Default frames are noisy and small; Nimbus is the frame pack that cursor deserves |
| **ElvUI / SUF** | Full UI | Bloat, not pad-native |
| **PallyCue** | One-button blessing cue | Different job; Nimbus should sit beside it, not absorb it |

---

## 15. Open questions

1. **Retail-first or Classic-first?** PallyCue's user is Classic/Deck. HotSpot is multi-flavor. Recommendation: Classic family first (smaller aura matrix, easier MVP), Retail layouts in the same toc set as soon as sockets are data-driven.
2. **Replace ConsolePort's raid cursor, or attach to it?** **Decided: never replace.** 100% compatible with CP's group cursor (see 7.2). Fallback cursor only when CP is not loaded.
3. **Should Jump to need be a hold-to-arm + tap, or a single tap?** Single tap is more PallyCue. Hold could preview the destination. Recommendation: single tap, optional preview pulse.
4. **Party-only mode for Deck dungeon grinding vs full raid?** Both, with Deck preset as default scale.
5. **New GitHub repo vs module next to PallyCue?** Separate addon, separate CurseForge project. Shared design language, not a monorepo unless you want one.

---

## 16. MVP milestone sketch

1. Secure 5-man pills that ConsolePort's raid cursor can scan and walk; halo follows CP's current node
2. Range fade, HP fill, incoming heals, death
3. Dispel pulse (class dispel mapping)
4. Jump to need (HP + dispel only)
5. Raid 10–40 layout, combat-safe roster
6. Aura sockets + `/nimbus` panel + hide Blizzard frames
7. Deck preset, packaging, icon, CurseForge listing

Ship when a pad healer can dungeon without the mouse. Polish the ring until it feels inevitable.
