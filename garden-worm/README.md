# Garden worm

A hungry worm crawls around the garden eating strawberries. Each one makes it longer. Reach the burrow in all four gardens without bumping into anything.

<p>
  <img src="images/garden-2.png" alt="Garden 2: a golden berry has appeared and its ring shows the time left" width="300">
  <img src="images/garden-4.png" alt="Garden 4: a very long worm, with the burrow open in the middle" width="300">
</p>

## About the game

| | |
|---|---|
| **Type of game** | Grid game where you grow longer |
| **Goal** | Reach the burrow in all four gardens |
| **Made with** | HTML and JavaScript |
| **Difficulty** | Medium |

**Features**

- Four gardens with different rock layouts
- Golden berries that vanish after 7 seconds
- A burrow that opens after 8 strawberries: leave safely, or stay for more points
- A worm that speeds up as it eats
- Three lives, and a saved best score
- Sound effects, with a mute button
- Keyboard and swipe controls

## About this guide

This guide explains how the game works and how its code works. If this is your first game, read the [Falling blocks guide](../falling-blocks/README.md) first. It explains the basics used here: the game loop, `dt`, coordinates and game states.

**New in this game:** moving on a grid, moving in timed steps, using a list as a body, remembering key presses, and smooth animation between squares.

## Play

Open `index.html` in any web browser by double-clicking it. There is nothing to install, and it works offline.

| Action | Keyboard | Phone or mouse |
|---|---|---|
| Turn | Arrow keys or W, A, S, D | Swipe on the garden |
| Start | Space or Enter | Tap the garden |
| Pause | P | Pause button |
| Sound on or off | M | Sound button |

## Rules

- The worm never stops. You only choose where it turns.
- Hitting the garden's edge, a rock or your own body costs a life. You have three. After a crash you restart the same garden and keep your score.
- The burrow opens after 8 strawberries. Crawl in to reach the next garden.
- The worm gets faster as it eats, and each garden starts faster than the last.

| You score | Points | Good to know |
|---|---|---|
| Strawberry | 10 | Makes you one square longer |
| Golden berry | 50 | Does not make you longer. Appears after every third strawberry and vanishes after 7 seconds |
| Entering the burrow | 100 | Only when it is open |

**The choice that makes it interesting:** once the burrow is open, you can leave safely or stay and eat more. Staying earns points, but a longer worm is harder to steer. This is **risk and reward**, like the coins in Falling blocks.

## How the code works

Everything is in `index.html`. The JavaScript is split into numbered sections, and the headings below use the same numbers.

### 1. Setup

The garden is a **grid** of 15 columns and 17 rows. In the earlier games a position was measured in pixels. Here it is a square:

```js
{ col: 4, row: 13 }
```

This makes many things simple. Two things touch if they have the same `col` and `row`, so there is no need to check for overlapping shapes.

The worm is a **list of squares**, and `worm[0]` is always its head.

Directions are data too. Going up changes the row by -1, going right changes the column by 1, and so on:

```js
up: { col: 0, row: -1 },    right: { col: 1, row: 0 }
```

### 2. Gardens

As in [Snowball smash](../snowball-smash/README.md), each level is a picture made of letters: `.` is grass, `#` is a rock, `H` is the burrow and `S` is where the worm's head starts.

### 3. Grid helpers

Small functions that answer simple questions, such as "are these the same square?". Giving them names makes the rules easier to read.

`randomFreeSquare()` decides where berries appear. It lists every empty square, then picks one. A simpler idea is to guess random squares until one is empty, but that gets slow when the worm fills most of the garden.

### 4. Input

**Remembering key presses**

The worm turns only when it reaches the next square. Suppose you quickly press Up then Left to make a U-turn. If the game kept only the latest key, the Up would be lost and the U-turn would fail. The game would feel as if it ignored you.

So turns wait in a list called `turns`, and the worm takes one per square:

```js
turns.push(next);               // a key press joins the back of the line
direction = turns.shift();      // the worm takes one from the front
```

A line like this, first in and first out, is called a **queue**. Remembering presses this way is called **input buffering**, and many games use it to feel responsive.

The queue holds two turns at most, so the worm does not keep obeying old key presses. Turning straight back is ignored, because the worm would instantly hit its own neck.

**Swipes**

When your finger has moved 24 pixels, the game compares the sideways and the up-down distance. The larger one decides the direction.

### 5. Game states

```mermaid
stateDiagram-v2
    [*] --> menu
    menu --> ready: newGame()
    ready --> playing: arrow, swipe or Space
    playing --> paused: P
    paused --> playing: P or Space
    playing --> crashed: crash()
    crashed --> ready: lives left
    crashed --> over: no lives left
    playing --> ready: next garden
    playing --> won: last garden done
    over --> ready: newGame()
    won --> ready: newGame()
```

The `crashed` state lasts 1.2 seconds. It shows the dizzy worm, so you can see what you hit.

### 6. Update

**Moving in steps**

The game still runs about 60 frames a second, but moving a square every frame would be far too fast. A timer adds up the time, and the worm moves only when enough has passed:

```js
stepTimer += dt;
if (stepTimer >= stepTime()) {
  stepTimer -= stepTime();
  step();
}
```

The code subtracts the step time instead of setting the timer to zero. Any small leftover then counts toward the next step, which keeps the rhythm even.

`stepTime()` is the number of seconds per square. It begins at 0.2, and shrinks by 0.004 for each strawberry and 0.012 for each garden. It never goes below 0.09.

**How the worm moves and grows**

It looks as if every part of the worm moves. In fact only two squares change: add one in front, and remove one at the back.

```
before:   [4] [3] [2]           head is at column 4
add:  [5] [4] [3] [2]           worm.unshift(head)
remove:   [5] [4] [3]           worm.pop()
```

To grow, skip the removal for one step. That is the whole trick:

```js
worm.unshift(head);
if (!eating) worm.pop();
```

**Checking for a crash**

Before moving, the game looks at the square in front. It is a crash if that square is outside the garden, a rock or part of the worm.

There is one exception. The tail's square is safe, because the tail moves away at the same moment. If the worm is eating, the tail stays, so that square counts as a crash.

### 7. Render

**Smooth movement between squares**

The rules jump from square to square, but jumping looks rough. So the drawing code works out how far the current step has got, from 0 (just started) to 1 (finished), and slides the head and tail by that amount:

```js
x = start + (end - start) * p;
```

At `p = 0` this gives the start, at `p = 1` the end, and at `p = 0.5` the point halfway. It is called **linear interpolation**, or **lerp**, and it is one of the most useful formulas in game development.

The rules and the picture are separate here: the rules use whole squares, and only the drawing is smooth.

**Drawing the worm**

The body is one thick pink line through the worm's squares, over a slightly thicker dark line that becomes the outline. A dashed line on top makes the rings. The ring around a golden berry shows how much time is left.

### 8. Sound

Sounds are made with code by `playTone()`, which is explained in the [Falling blocks guide](../falling-blocks/README.md#7-sound). Each event has its own sound: eating, the golden berry, the burrow opening, crashing, reaching the next garden, winning and losing.

### 9. The game loop

The same loop as before: `update(dt)`, then `render()`, about 60 times a second.

## Experiments to try

Change one thing in a text editor, save, then refresh the browser.

| Find this | Try | What happens |
|---|---|---|
| `0.2 - garden * 0.012` | `0.3 - garden * 0.012` | A slower, easier worm |
| `FRUITS_TO_OPEN = 8` | `FRUITS_TO_OPEN = 20` | A much longer worm before you can leave |
| `GOLD_SECONDS = 7` | `GOLD_SECONDS = 4` | You have to hurry for golden berries |
| `turns.length >= 2` | `turns.length >= 1` | Quick U-turns stop working, so you can feel why the queue helps |

**Design your own garden:** add a new block of text to `GARDENS`. Use 17 lines of 15 letters, with one `H` and one `S`. Leave at least two grass squares to the left of `S` for the worm's body. Avoid dead ends, because the worm cannot turn around in them.

## Word list

| Word | Meaning |
|---|---|
| Grid | A board made of equal squares |
| Input buffering | Remembering key presses until the game can use them |
| Interpolation (lerp) | Working out a point between two others |
| Queue | A list where the first thing in is the first thing out |
| Step | One move of the worm, from a square to the next |
