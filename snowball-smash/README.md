# Snowball smash

A penguin bounces a snowball to smash ice blocks and free the fish frozen inside. Clear all four levels to win.

<p>
  <img src="images/level-2.png" alt="Level 2: a freed pink fish falling while the penguin bounces the snowball" width="300">
  <img src="images/level-4.png" alt="Level 4: three snowballs in play and a wide orange plank" width="300">
</p>

## About the game

| | |
|---|---|
| **Type of game** | Brick breaker |
| **Goal** | Smash all the ice in four levels |
| **Made with** | HTML and JavaScript |
| **Difficulty** | Easy to medium |

**Features**

- Four levels, with light ice and tougher dark ice
- Aim by choosing where the snowball lands on the plank
- Three power-ups frozen in the ice: a wider plank, extra snowballs and an extra life
- Three lives, and a saved best score
- Sound effects, with a mute button
- Keyboard, mouse and touch controls

## About this guide

This guide explains how the game works and how its code works. If this is your first game, read the [Falling blocks guide](../falling-blocks/README.md) first. It explains the basics used here: the game loop, `dt`, coordinates and game states.

**New in this game:** bouncing a ball, aiming, circle collisions, levels made from text, lives and power-ups.

## Play

Open `index.html` in any web browser by double-clicking it. There is nothing to install, and it works offline.

| Action | Keyboard | Mouse | Phone |
|---|---|---|---|
| Move | Left and right arrows, or A and D | Move over the game | Slide your finger |
| Start, or throw the snowball | Space or Enter | Click | Lift your finger |
| Pause | P | Pause button | Pause button |
| Sound on or off | M | Sound button | Sound button |

## Rules

- Keep the snowball out of the sea. If you lose every snowball, you lose a life. You start with three.
- Light ice breaks in one hit. Dark ice takes two.
- Catch falling fish on the plank for a power-up:

| Fish | Power |
|---|---|
| Orange | A wider plank for 12 seconds |
| Purple | Two extra snowballs |
| Pink | One extra life |

| You score | Points |
|---|---|
| Each hit on a block | 10 |
| Catching a fish | 50 |
| Clearing a level | 100 |

## How the code works

Everything is in `index.html`. The JavaScript is split into numbered sections, and the headings below use the same numbers.

### 1. Setup

This creates the data: the plank (`paddle`), and lists of snowballs, ice blocks, fish and ice shards. The snowballs are in a list because the purple fish can add more.

Values you might want to change, such as `NORMAL_WIDTH` and `MAX_SPEED`, have names in capital letters at the top. Developers do this so the numbers are easy to find and to understand.

### 2. Levels

Each level is a small picture made of letters:

```js
['....22....',
 '...1MM1...',
 '..111111..',
 '.11W11L11.',
 '2222222222']
```

| Letter | Block |
|---|---|
| `.` | Empty space |
| `1` | Light ice, one hit |
| `2` | Dark ice, two hits |
| `W` `M` `L` | Light ice with an orange, purple or pink fish inside |

`buildLevel()` reads the letters one by one and creates a block for each. The column decides `x` and the row decides `y`.

Keeping levels as **data**, separate from the rules, means you can design a new level without touching the rest of the code.

### 3. Input

The keyboard works as in Falling blocks. The mouse and finger are new. The game may be shown smaller than its real width of 480, so the position has to be converted:

```js
const x = (e.clientX - box.left) * W / box.width;
```

For example, if the game is shown 240 wide, a finger 120 from its left edge is at `120 * 480 / 240 = 240`, the middle.

### 4. Game states

```mermaid
stateDiagram-v2
    [*] --> menu
    menu --> ready: newGame()
    ready --> playing: throwBall()
    playing --> paused: P
    paused --> playing: P or Space
    playing --> ready: life lost, or next level
    playing --> over: no lives left
    playing --> won: last level cleared
    over --> ready: newGame()
    won --> ready: newGame()
```

The same Space key does different things in different states. `action()` looks at the state and decides. In `ready`, the snowball sits on the plank so you can choose where to throw from.

### 5. Update

**Velocity: speed with a direction**

Each snowball has `vx` (sideways speed) and `vy` (up or down speed). Together they are its **velocity**. Every step adds them to its position.

Bouncing means flipping one of them:

- Hit a side wall: flip `vx`.
- Hit the top: flip `vy`.

**Aiming with the plank**

A plain flip would make the snowball follow the same path forever, and you could not aim. Instead, the landing spot chooses the angle:

| Where it lands | `where` | Direction |
|---|---|---|
| Left end | -1 | 60 degrees to the left |
| Middle | 0 | Straight up |
| Right end | 1 | 60 degrees to the right |

```js
aim(ball, where * MAX_ANGLE);
```

`aim()` turns the angle into a velocity using sine and cosine:

```js
ball.vx = ball.speed * Math.sin(angle);    // how much goes sideways
ball.vy = -ball.speed * Math.cos(angle);   // how much goes up
```

You do not need to know the maths by heart. At angle 0, sine is 0 and cosine is 1, so all the speed goes up. As the angle grows, more of it goes sideways. The minus sign is there because `y` grows downward.

The 60 degree limit matters. Without it, a snowball could travel almost flat and take ages to come back down.

**Does a circle touch a rectangle?**

1. Find the point of the rectangle nearest to the circle's centre.
2. Measure the distance between that point and the centre.
3. If it is shorter than the radius, they touch.

```js
const nearX = Math.max(box.x, Math.min(ball.x, box.x + box.w));
const nearY = Math.max(box.y, Math.min(ball.y, box.y + box.h));
const dx = ball.x - nearX, dy = ball.y - nearY;
return dx * dx + dy * dy < ball.r * ball.r;
```

The last line is Pythagoras. It compares squared distances, which gives the same answer without needing a square root.

**Which side of the block was hit?**

The code measures how deep the snowball is inside the block, sideways and up-down. The smaller number shows the side it came in from. From the left or right, flip `vx`. From above or below, flip `vy`.

**Small steps, so nothing is skipped**

A fast object can be in front of a thin block in one frame and behind it in the next, without ever touching it. This bug is called **tunnelling**. `moveBall()` prevents it by splitting each move into steps of 4 pixels or less and checking for hits after each one.

**Getting harder**

Each plank hit makes the snowball 2% faster, up to a limit of 540 pixels per second. Each new level also starts 25 faster than the one before, beginning at 320.

**Power-ups**

When a block with a fish breaks, the fish joins the `fish` list and falls. If it overlaps the plank, `usePower()` runs. The wide plank uses a countdown, `wideTimer`, and returns to normal when it reaches zero. The plank blinks for the last 3 seconds as a warning.

### 6. Render

Everything is drawn from simple shapes, back to front, with no picture files. A few touches of **juice**:

- The penguin's eyes follow the snowball.
- Broken ice throws out shards. These are **particles**: small, short-lived pieces that are only decoration.
- The sea moves in waves, using `Math.sin(time)`.

### 7. Sound

Sounds are made with code by `playTone()`, which is explained in the [Falling blocks guide](../falling-blocks/README.md#7-sound). Here there is a different sound for bouncing, cracking, smashing, catching a fish, losing a life, winning and losing.

### 8. The game loop

The same loop as before: `update(dt)`, then `render()`, about 60 times a second.

## Experiments to try

Change one thing in a text editor, save, then refresh the browser.

| Find this | Try | What happens |
|---|---|---|
| `NORMAL_WIDTH = 92` | `NORMAL_WIDTH = 60` | A smaller plank makes the game much harder |
| `MAX_ANGLE = Math.PI / 3` | `MAX_ANGLE = Math.PI / 6` | Bounces stay steeper, so aiming at the sides is harder |
| `{ W: '#ff8a1f',` | `{ W: '#22aa55',` | Orange fish become green |
| `ball.speed * 1.02` | `ball.speed * 1.10` | The snowball speeds up quickly |

**Design your own level:** add a new block of text to `LEVELS`. Use 10 letters per line and put a comma after the block. The game finds it automatically.

## Word list

| Word | Meaning |
|---|---|
| Angle | A direction, measured here from straight up |
| Particle | A tiny short-lived object used for visual effect |
| Power-up | An item that gives the player a bonus |
| Radius | The distance from a circle's centre to its edge |
| Tunnelling | A bug where a fast object passes through another without touching it |
| Velocity | Speed together with a direction |
