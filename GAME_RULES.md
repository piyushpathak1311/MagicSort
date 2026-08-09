# Magic Sort — Game Rules (Developer Reference)

Simple language rules for your game logic. Each rule maps to code in `PourRules.swift` and `GameViewModel.swift`.

## 1. Core Objective

Sort all colored liquid until **every bottle is either empty or holds exactly one color** with no mixed layers left. Each full bottle should contain only one distinct color.

**Code:** `PourRules.isWin(bottles:)`

---

## 2. Selection Rules (Picking a Bottle)

| Rule | Description |
|------|-------------|
| Must have liquid | Player can only select a bottle that contains at least one section. |
| Empty = no pick | Empty bottles cannot be selected as the pour source. |
| Lift on select | Selected bottle visually lifts up; tap again to put it down. |

**Code:** `PourRules.canSelect(_:)` · `GameViewModel.selectBottle(at:)`

---

## 3. Destination Rules (Where to Pour)

| Rule | Description |
|------|-------------|
| Not itself | Cannot pour a bottle into itself. |
| Needs space | Destination must have empty room at the top. |
| Empty accepts any | If destination is empty, any top color may be poured in. |
| Match top colors | If destination has liquid, the top color of both bottles must match. |

**Code:** `PourRules.canPour(from:to:)`

---

## 4. Pouring Rules (Moving Liquid)

| Rule | Description |
|------|-------------|
| Same-color block | Only the continuous top block of the same color moves. |
| All or partial | If 2 blue sections sit on top, both pour together when space allows. |
| Stops when full | Pour stops when the destination bottle is full. |
| Stops when done | Pour stops when all connected same-color units have moved. |
| Hidden reveal | Hidden (`?`) sections reveal when they become the top section. |

**Code:** `PourRules.pour(from:to:)` · `PourRules.topPourableCount(in:)`

---

## 5. Win and Fail Conditions

### Win

The player wins when:
- Every non-empty bottle is **full** and contains **one color only**
- No bottle has mixed colors
- All hidden sections on sorted bottles are revealed

**Code:** `PourRules.isWin(bottles:)` · `Bottle.isSorted`

### Soft lock (stuck)

The game is stuck when **no valid pour** remains. The player should use **Undo** or **Restart**.

**Code:** `PourRules.hasValidMove(bottles:)` · `GameStatus.stuck`

---

## 6. State Checks (Four Primary Checks)

Your code should evaluate these in order on each tap:

1. **Selection** — Can this bottle be picked? (`canSelect`)
2. **Destination** — Is this pour legal? (`canPour`)
3. **Pouring** — Move the top color block (`pour`)
4. **Winning** — Is the board solved or stuck? (`isWin` / `hasValidMove`)

---

## 7. Hidden Sections (Extra Challenge)

- Some **lower** sections start hidden and display as `?`
- The **top section must never be hidden** — players always see the pourable color
- When a hidden section becomes the top layer after a pour, it is revealed automatically
- Hidden sections do not change pour rules; matching always uses the visible top color

**Code:** `Section.isHidden` · `Bottle.hideLowerSections` · `Bottle.enforceTopRevealed()`

## 8. Stack Behavior

- Each bottle is a **stack** (bottom → top)
- Only the **top layer** can be picked up and poured
- If several same-color layers sit on top, they pour together as one block
- Middle and bottom layers cannot move until they reach the top

**Code:** `Bottle.pop()` · `Bottle.push()` · `PourRules.pour(from:to:)`
