# Jelly patrol

Space is full of hungry sea creatures. Fly your small ship through ten waves of them and defeat the jelly queen twice to win.

<p>
  <img src="images/wave-9.png" alt="Wave 9: jellies, squid and a puffer attacking the ship" width="300">
  <img src="images/queen.png" alt="The angry jelly queen on wave 5, surrounded by bullets" width="300">
</p>

## About the game

| | |
|---|---|
| **Type of game** | Space shooter |
| **Goal** | Survive ten waves and defeat the jelly queen twice |
| **Made with** | HTML and JavaScript |
| **Difficulty** | Medium to hard |

**Features**

- Ten waves and three kinds of enemy, each with its own behaviour
- A boss that changes her attacks at half health
- A weapon with three levels, improved by capsules
- Three lives, and up to five with extras
- Explosions, screen shake and a starry sky with depth
- Sound effects, with a mute button
- Keyboard, mouse and touch controls

## About this guide

This guide explains how the game works and how its code works. If this is your first game, read the [Falling blocks guide](../falling-blocks/README.md) first. It explains the basics used here: the game loop, `dt`, coordinates and game states.

**New in this game:** shooting, aiming, enemies that behave differently, waves, a boss, safe time after a hit, and a sky with depth.

## Play

Open `index.html` in any web browser by double-clicking it. There is nothing to install, and it works offline.

| Action | Keyboard | Mouse | Phone |
|---|---|---|---|
| Fly | Arrow keys or W, A, S, D | Move over the game | Slide your finger |
| Fire | Hold Space | Hold the button | Fires while you touch |
| Start | Space or Enter | Click | Tap |
| Pause | P | Pause button | Pause button |
| Sound on or off | M | Sound button | Sound button |

## Rules

- Defeat every creature in a wave to reach the next one. Creatures you miss come back.
- You have three lives, and can hold five at most.
- Touching a creature or its bullet costs a life and one weapon level. You then blink for 2 seconds and cannot be hurt.
- Every eighth creature you defeat drops a capsule. It makes your weapon stronger, up to level 3. After that, it gives an extra life.
- Defeating the queen also gives an extra life.

| Creature | Hits needed | Points | What it does |
|---|---|---|---|
| Jelly | 1 | 20 | Drifts down, swaying from side to side |
| Squid | 2 | 30 | Stops, takes aim, then dives at you |
| Puffer | 4 | 50 | Stays high and spits at you |
| Jelly queen | 110, then 220 | 500 | Boss of waves 5 and 10. Gets angrier at half health |

You also score 25 for each capsule and 100 for clearing a wave.

## How the code works

Everything is in `index.html`. The JavaScript is split into numbered sections, and the headings below use the same numbers.

### 1. Setup

The ship, shots, enemy bullets, enemies and capsules are all treated as **circles**. Each has `x` and `y` for its centre and `r` for its radius.

The ship's radius is 9, though its picture is about 40 wide. Only its middle can be hurt, so a bullet can brush past a wing. Shooting games often do this, because it lets you squeeze through gaps.

### 2. Creatures and waves

Creatures and waves are **data**, kept apart from the rules:

```js
squid: { r: 15, health: 2, points: 30, color: '#ffd45e' }
```

```js
[{ kind: 'jelly', count: 8, start: 0, gap: 0.7 },
 { kind: 'squid', count: 3, start: 2, gap: 2 }]
```

The second example is a wave. It means "8 jellies, one every 0.7 seconds, and 3 squid, starting after 2 seconds, one every 2 seconds". `startWave()` turns this into a list of creatures with arrival times, and `spawn()` adds each one to the game when its time comes.

### 3. Input

Keyboard keys are remembered in `held`, as in the earlier games.

Mouse and touch behave differently on purpose. With a mouse, the ship goes to the pointer. With a finger that would hide the ship under your hand, so it moves by the same *amount* as your finger instead.

### 4. Game states

```mermaid
stateDiagram-v2
    [*] --> menu
    menu --> intro: newGame()
    intro --> playing: after 1.6 seconds
    playing --> intro: wave cleared
    playing --> over: no lives left
    playing --> won: last wave cleared
    over --> intro: newGame()
    won --> intro: newGame()
```

You can also pause during `intro` and `playing`. The game remembers which one to go back to.

After a game ends, Space does nothing for 0.8 seconds. You were probably still firing, and this stops you skipping your score by accident.

### 5. Maths helpers

**Do two circles touch?**

They do if the distance between their centres is less than their two radii added together:

```js
Math.hypot(a.x - b.x, a.y - b.y) < a.r + b.r
```

`Math.hypot` uses Pythagoras to get the distance. This is the simplest collision check there is, which is why many games use circles.

**Aiming**

To fly from one point toward another at a set speed:

1. Subtract the positions to get the gap, `dx` and `dy`.
2. Divide both by the distance. This gives an arrow of length 1 that keeps only the *direction*.
3. Multiply by the speed.

```js
vx: dx / distance * speed,
vy: dy / distance * speed
```

Step 2 is called **normalising**. Without it, bullets aimed at something far away would fly faster than bullets aimed at something close.

### 6. Update

**Flying diagonally**

Pressing Right and Up together would move the ship its full speed in both directions, which adds up to about 1.41 times too fast. Multiplying both by 0.707 fixes it.

**Firing**

While you hold fire, a timer allows one shot every 0.18 seconds. This is called a **cooldown**. Without it you would fire 60 shots a second.

**How enemies think**

Each kind of creature has its own small function in `BRAINS`. In games, the code that decides what enemies do is called **AI**, even when it is this simple.

| Creature | Idea |
|---|---|
| Jelly | Moves down while `Math.sin` sways it left and right |
| Squid | A small state machine: enter, aim, dive |
| Puffer | Swings from side to side and fires on a timer |
| Queen | Two moods, each with its own attacks |

The squid's states look like this:

```mermaid
stateDiagram-v2
    [*] --> enter
    enter --> aim: reached its spot
    aim --> dive: after 0.8 seconds
    dive --> enter: left the screen
```

While aiming, it trembles. It then dives at where you *were*, so you can dodge by moving. A warning like this is called a **telegraph**. It is what makes a dangerous enemy feel fair. The puffer does the same by swelling up just before it spits.

**The boss**

At first the queen spreads seven bullets downward. At half health she gets angry, the screen shakes, and she takes three attacks in turn: a ring of bullets, two new jellies, then three bullets aimed at you. Changing behaviour like this is called a **boss phase**. It keeps a long fight interesting.

**Safe time after a hit**

After a hit, `ship.safe` counts down from 2 seconds, and you cannot be hurt until it reaches zero. Without it, touching a creature would cost a life on every frame, and you would lose them all at once.

### 7. Render

**A sky with depth**

The stars are in three layers. Near stars are bigger and move faster, and far stars are smaller and slower. Your brain reads this as depth, as when trees rush past a car window while mountains hardly move. It is called **parallax**.

**Juice**

- Creatures flash white when hit, so you know your shot counted.
- Defeated creatures burst into sparks.
- The screen shakes when you are hurt. This is turned off if your computer is set to reduce motion.

### 8. Sound

Sounds are made with code by `playTone()`, which is explained in the [Falling blocks guide](../falling-blocks/README.md#7-sound). The shot sound is much quieter than the others, because it plays several times a second.

### 9. The game loop

The same loop as before: `update(dt)`, then `render()`, about 60 times a second.

## Experiments to try

Change one thing in a text editor, save, then refresh the browser.

| Find this | Try | What happens |
|---|---|---|
| `FIRE_WAIT = 0.18` | `FIRE_WAIT = 0.08` | Much faster firing |
| `y: 540, r: 9` | `y: 540, r: 20` | The whole ship can be hurt, so you can feel why a small circle is kinder |
| `e.timer = 0.8` | `e.timer = 0.2` | Squid dive almost without warning |
| `DROP_EVERY = 8` | `DROP_EVERY = 3` | Many more capsules |

**Design your own wave:** add a new line to `WAVES`, and remember the comma between waves. The game finds it automatically.

## Word list

| Word | Meaning |
|---|---|
| AI | The code that decides what enemies do |
| Boss | A strong enemy with its own special fight |
| Cooldown | The time you must wait before doing something again |
| Normalise | To keep an arrow's direction but make its length 1 |
| Parallax | Near things moving faster than far things, which gives depth |
| Telegraph | A warning before an enemy attacks |
| Wave | A group of enemies that arrives together |
