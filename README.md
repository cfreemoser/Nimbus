# Nimbus

**A quiet halo for the people who need you.**

Lightweight party frames for **Steam Deck / ConsolePort**. Silent when the group is healthy. The unit that needs you — and the unit your cursor is on — get a luminous halo. Everything else recedes.

Not a HotSpot clone. Sparse pills, not dense Grid boxes. Not a second raid cursor: when ConsolePort is loaded, Nimbus is only the frames that cursor walks.

## Install

1. Copy the `Nimbus` folder into `World of Warcraft/_classic_/Interface/AddOns/`
   (or `_classic_era_` / `_classic_tbc_`).
2. Restart the client and enable **Nimbus**.
3. Enable ConsolePort’s **raid / group cursor**. D-pad should walk only Nimbus pills.

## Use

- Thin class hairline, low-opacity HP fill, incoming heals as a lighter wash.
- Party pills or a combat-frozen raid grid (10–40). One node per unit.
- Up to three class-aware aura sockets (filled = your HoT is up).
- Out of range fades the whole pill. Dead is a single hairline. Offline shows `DC`.
- `/nimbus` or `/nm` opens setup. `/nm reset` recenters. `/nm lock` toggles drag.
- Bind **Nimbus → Jump to need** to a Deck paddle. It snaps the halo (and ConsolePort’s cursor) to a dispellable or injured ally.

## ConsolePort

Nimbus never rebinds the keys CP uses to move the raid cursor. Each pill is a protected `SecureUnitButtonTemplate` with a real unit id and no `action` attribute, so CP’s scan can land on it. The nimbus ring follows CP’s current node. Optional: mute CP’s cursor art so only the ring shows (input and heal reroute stay with CP).

If ConsolePort is not loaded, a thin D-pad walker is used instead. Two cursors at once is a defect.

Vanilla / TBC / Wrath Classic. Spec is in `docs/PRD.md`.
