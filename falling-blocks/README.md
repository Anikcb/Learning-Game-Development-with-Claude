# Falling blocks

Move left and right to dodge the crates falling from the sky, and catch coins for bonus points. Survive as long as you can.

<p>
  <img src="images/action.png" alt="Crates and a coin falling towards the yellow player late in a round" width="300">
  <img src="images/coin.png" alt="The player catching a coin, with +50 floating up" width="300">
</p>

## About the game

| | |
|---|---|
| **Type of game** | Arcade dodging game |
| **Goal** | Survive as long as you can and beat your best score |
| **Made with** | HTML and JavaScript |
| **Difficulty** | Easiest: start here |

**Features**

- Crates that fall faster and more often the longer you last
- Spinning coins worth 50 points, which tempt you into danger
- A best score that is saved in your browser
- Sound effects, with a mute button
- Keyboard controls, and on-screen buttons for phones

## About this guide

This guide explains how the game works and how its code works. It assumes you have never made a game.

## Play

Open `index.html` in any web browser by double-clicking it. There is nothing to install, and it works offline.

| Action | Keyboard | Phone or mouse |
|---|---|---|
| Move left | Left arrow or A | Left button |
| Move right | Right arrow or D | Right button |
| Start or restart | Space or Enter | Middle button |
| Sound on or off | M | Sound button |

## Rules

- You score 10 points for every second you survive.
- Each coin you catch adds 50 points.
- Touching a crate ends the round.
- Crates get faster and more frequent over time.
- Your best score is saved in your browser.

## The big idea: a game is numbers, redrawn quickly

The computer does not know what a "crate" is. It stores numbers, such as a position and a size. Many times a second the game changes those numbers a little and draws a fresh picture from them. Your eyes join the pictures into movement, as with film.

One picture is a **frame**. Most screens show 60 frames per second. The cycle that makes each frame is the **game loop**:

```mermaid
flowchart LR
    A[Input<br>Which keys are held?] --> B[Update<br>Change the numbers]
    B --> C[Render<br>Draw the numbers]
    C --> A
```

## What is in the file

Everything is in `index.html`, written in three languages:

| Language | Its job here |
|---|---|
| HTML | Puts things on the page: the title, the buttons and the **canvas**, a blank rectangle that code can draw on |
| CSS | Sets how the page looks: colours, spacing and layout |
| JavaScript | The game itself: rules, movement and drawing. It sits between the `<script>` tags |

The JavaScript is split into numbered sections. The headings below use the same numbers.

### 1. Setup

This section creates the data that describes the game world.

```js
const player = { x: W / 2 - 20, y: GROUND - 40, w: 40, h: 40, speed: 320 };
let blocks = [];          // every falling crate lives in this list
let coins = [];           // every falling coin lives in this list
let state = 'menu';       // 'menu', 'playing' or 'over'
let fallSpeed = 160;      // how fast crates fall; grows over time
```

- `const` makes a name that always refers to the same thing. `let` makes one that can be replaced later.
- `{ }` groups related values into an **object**. `[ ]` makes a **list**.
- `x` and `y` say where something is. `(0, 0)` is the **top-left** corner of the canvas, `x` grows to the right, and `y` grows **downward**. So "falling" means `y` gets bigger.
- `w` and `h` are width and height. The canvas is 400 wide and 600 tall.

### 2. Input

The browser reports when a key goes down and when it comes up. The game needs to know whether a key is being *held*, so it keeps a note:

```js
const held = { left: false, right: false };
```

A key going down sets the value to `true`, and coming up sets it back to `false`. The on-screen buttons change the same note, so the rest of the game does not care whether you use a keyboard or a phone.

### 3. Game states

The game is always in exactly one state. This pattern is called a **state machine**.

```mermaid
stateDiagram-v2
    [*] --> menu
    menu --> playing: start()
    playing --> over: hit by a crate
    over --> playing: start()
```

- `start()` clears the last round and begins a new one.
- `gameOver()` ends the round. If you beat your record, it saves the new one in `localStorage`, a small store in your browser.

### 4. Update

This is the rule book. It runs once per frame, and the rules only apply while the state is `playing`.

**Moving at the same speed on every computer**

```js
if (held.left)  player.x -= player.speed * dt;
if (held.right) player.x += player.speed * dt;
player.x = Math.max(0, Math.min(W - player.w, player.x));
```

`dt` ("delta time") is the number of seconds since the last frame. Speed is in pixels per second, so `speed * dt` is how far to move in this frame. A faster screen takes more, smaller steps and covers the same distance. The last line stops the player leaving the screen.

**Creating crates**

A timer counts down. When it reaches zero, a new crate joins the list just above the screen, with a random position, size (26 to 56 pixels), colour and speed. Then the timer restarts.

**Creating coins**

Coins work the same way as crates: a list, a timer and a falling speed. The first coin appears after 2 seconds, then a new one every 2 to 4 seconds. Coins fall at 80% of the base speed.

**Getting harder**

```js
fallSpeed += 12 * dt;
spawnTimer = Math.max(0.18, 0.9 - fallSpeed / 600);
```

The base speed rises by 12 every second, and each new crate gets 80% to 130% of it. A higher speed also shortens the wait between crates:

| Time survived | Base fall speed (pixels per second) | Wait between crates |
|---|---|---|
| 0 seconds | 160 | 0.63 seconds |
| 10 seconds | 280 | 0.43 seconds |
| 20 seconds | 400 | 0.23 seconds |
| 30 seconds | 520 | 0.18 seconds |
| 60 seconds | 880 | 0.18 seconds |

The wait never drops below 0.18 seconds, but the fall speed has no limit.

**Removing old crates**

```js
blocks = blocks.filter(b => b.y < H);
```

This keeps only crates still on the screen, and coins are cleaned up the same way. Without it the list would grow forever and slow the game down.

**Detecting a hit**

The game treats the player, crates and coins as rectangles. Two rectangles overlap only when **all four** checks are true:

```js
function overlaps(a, b) {
  return a.x < b.x + b.w &&   // a's left side is left of b's right side
         a.x + a.w > b.x &&   // a's right side is right of b's left side
         a.y < b.y + b.h &&   // a's top is above b's bottom
         a.y + a.h > b.y;     // a's bottom is below b's top
}
```

The same function is used for both, but the result is different: a crate ends the round, while a coin adds points and disappears.

The rectangle used for this check is the **hitbox**. The game uses two sizes for the player, and both help you:

- **Crates** use a smaller box, 28 x 32. The player is round, so a full-size square would count hits on its empty corners. Near misses feel fair.
- **Coins** use the full 40 x 40 box, so they are easy to catch.

**Why coins make the game better**

Without coins, the only choice is where to hide. A coin gives you a reason to move into danger: is 50 points worth the risk? Designers call this **risk and reward**.

### 5. Render

Each frame is painted from scratch, back to front: sky, hills, ground, coins, crates, player, then text. Whatever is painted later covers what came before.

There are no picture files. Everything is built from rectangles, circles and lines. The player's eyes look the way you move, it bobs as it walks, and its smile turns into a frown when you lose. Developers call small touches like these **juice**.

The coin is a flat ellipse whose width shrinks and grows over time, which makes it look like it is spinning. Catching one shows a "+50" that floats up and disappears.

### 6. The game loop

```js
function loop(now) {
  const dt = Math.min(0.05, (now - last) / 1000);
  last = now;
  update(dt);
  render();
  requestAnimationFrame(loop);
}
```

`requestAnimationFrame` asks the browser to run the function again for the next frame. Browsers pause this in a hidden tab, so the first `dt` after you return could be huge and crates would jump. `Math.min(0.05, ...)` caps it to prevent that.

### 7. Sound

There are no audio files. The browser has a built-in sound maker, the **Web Audio API**, and the game uses it to create each sound from simple tones.

```js
playTone(from, to, length, type, volume, delay)
```

| Value | Meaning |
|---|---|
| `from`, `to` | Pitch in hertz at the beginning and end. Higher numbers sound squeakier |
| `length` | How long the tone lasts, in seconds |
| `type` | The shape of the sound wave: `triangle` is soft, `square` sounds like an old game console, `sawtooth` buzzes |
| `volume` | How loud it starts. It then fades out |
| `delay` | How long to wait before playing, so tones can follow each other |

Inside `playTone`, an **oscillator** makes the tone, a **gain** controls its volume, and the result goes to the speakers:

```mermaid
flowchart LR
    A[Oscillator<br>makes the tone] --> B[Gain<br>sets the volume] --> C[Speakers]
```

| Sound | When it plays | How it is made |
|---|---|---|
| Start | `start()` runs | Two rising notes |
| Coin | A coin is caught | Two high notes, the second higher |
| Game over | `gameOver()` runs | One note sliding from 300 down to 60 hertz |

Browsers block sound until you click or press a key, so that pages cannot make noise on their own. This works out well here, because the first sound plays when you press Start. Your sound on or off choice is saved in `localStorage`, like your best score.

## Experiments to try

Change one value in a text editor, save, then refresh the browser.

| Find this | Try | What happens |
|---|---|---|
| `speed: 320` | `speed: 500` | The player moves faster |
| `fallSpeed += 12 * dt` | `fallSpeed += 30 * dt` | The game gets hard much sooner |
| `26 + Math.random() * 30` | `50 + Math.random() * 40` | Bigger crates that are harder to dodge |
| `COIN_POINTS = 50` | `COIN_POINTS = 200` | Coins matter more than surviving |
| `playTone(300, 60, 0.6, 'sawtooth', 0.2)` | `playTone(60, 300, 0.6, 'sawtooth', 0.2)` | The game-over sound rises instead of falling |

`fallSpeed = 160` appears twice. Change the one inside `start()`, because it is the one used when a round begins.

## Word list

| Word | Meaning |
|---|---|
| Canvas | The area of a web page that code can draw on |
| Collision | Two game objects touching or overlapping |
| Delta time (`dt`) | Seconds since the previous frame |
| Frame | One complete picture of the game |
| Function | A named piece of code that can be run when needed |
| Game loop | The repeating cycle of input, update and render |
| Hitbox | The invisible shape used to detect a collision |
| Oscillator | A sound maker that produces a steady tone |
| Pixel | One dot of the picture; used here to measure distance |
| Spawn | To create a new object during play |
| State | What is true in the game right now |
