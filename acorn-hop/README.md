# Acorn hop

A squirrel runs and jumps through an autumn forest to reach its tree house. Collect the acorns, and avoid the thorns, the hedgehogs and the gaps. There are three levels.

<p>
  <img src="images/level-2.png" alt="Level 2: the squirrel jumping between branches above a hedgehog" width="640">
</p>
<p>
  <img src="images/title.png" alt="The title screen, with the squirrel and its tree house" width="315">
  <img src="images/level-1.png" alt="Level 1: the squirrel jumping over a gap towards two acorns" width="315">
</p>

## About the game

| | |
|---|---|
| **Type of game** | Platformer |
| **Goal** | Reach the tree house in three levels |
| **Made with** | Godot 4.8 and GDScript |
| **Difficulty** | Medium |

**Features**

- Three levels with gaps, branches, thorns and patrolling hedgehogs
- 30 acorns to collect
- High jumps and small hops, depending on how long you hold the key
- Unlimited tries, with a count of your tumbles
- A camera that follows you, and hills that move with depth
- Levels you can edit with the mouse, without code
- Sound effects, with a mute key
- Keyboard controls

## About this guide

This is the first game here made with **Godot**, a free game engine. This guide explains how to open it, how Godot works, how the code works, and how to build your own levels with the mouse.

## Open and play

1. Install [Godot 4.8](https://godotengine.org/download/) (the standard version, not .NET) and open it.
2. Click **Import**, choose the `project.godot` file in this folder, and confirm.
3. Press the **Play** button at the top right. On a Mac the shortcut is Cmd + B, and on Windows it is F5.

| Action | Keys |
|---|---|
| Run | Left and right arrows, or A and D |
| Jump | Space, up arrow or W. Hold for a high jump, tap for a small hop |
| Restart the level | R |
| Sound on or off | M |

## Rules

- Reach the tree house to finish a level.
- Touching thorns or a hedgehog, or falling into a gap, sends you back to the start of the level. You keep the acorns you have collected.
- You have unlimited tries. The game counts your tumbles, so try for all the acorns with none.

## What an engine does for you

In the HTML games we wrote everything ourselves. Godot already has most of it:

| In the HTML games | In Godot |
|---|---|
| We wrote the game loop | Godot runs it and calls your `_process` and `_physics_process` |
| We wrote collision checks | You draw a collision shape, and Godot tells you when things touch |
| We drew pictures with code | You place picture files in a scene |
| Levels were letters in the code | You paint levels with the mouse |
| We made sounds with code | You play sound files |

The ideas are the same ones you know: `delta` is our `dt`, and `y` still grows downward.

## How Godot is organised

**Nodes** are the building blocks. Each does one job: show a picture, detect a touch, play a sound.

**Scenes** are nodes grouped together and saved in a file. The squirrel is a scene:

```
Player       CharacterBody2D     a body that moves and hits floors
├── Sprite   AnimatedSprite2D    the pictures: idle, run, jump, hurt
├── Shape    CollisionShape2D    the hitbox
└── Camera   Camera2D            follows the squirrel
```

Scenes can contain other scenes. A level contains a player scene, many acorn scenes and so on. If you change `acorn.tscn`, every acorn in every level changes.

**Scripts** are code attached to a node, written in **GDScript**, which looks like Python.

**Signals** are messages. When something enters an acorn's area, the acorn gets the signal `body_entered` and runs a function. You do not have to check for a touch in every frame.

### The folders

| Folder | What is inside |
|---|---|
| `levels` | The three levels. This is where you will work most |
| `scenes` | The player, acorn, thorns, hedgehog, tree house, background and screens |
| `scripts` | The code |
| `art` | The pictures, as SVG files |
| `sounds` | The sound files |

Files ending in `.import` and `.uid` are made by Godot. Leave them alone, but keep them in Git.

## How the code works

### `player.gd`: running and jumping

**Gravity.** Every step, the squirrel's downward speed grows a little. A jump simply sets that speed to a large upward value, and gravity does the rest: it slows the rise, stops it, then pulls the squirrel down.

```gdscript
velocity.y = minf(velocity.y + gravity * delta, fall_limit)
```

**Smooth running.** `move_toward` changes the speed gradually, so the squirrel speeds up and slows down instead of starting and stopping instantly.

**`move_and_slide()`** moves the squirrel and stops it at floors and walls. This one line replaces a lot of difficult code.

**Three tricks that make jumping feel good:**

| Trick | What it does |
|---|---|
| Coyote time | You can still jump for 0.1 seconds after running off an edge |
| Jump buffer | If you press jump up to 0.12 seconds before landing, it still counts |
| Variable height | Letting go early cuts the jump short |

Players rarely notice these, but without them a game feels as if it ignores your key presses. Many platformers use them.

### `hedgehog.gd`: walking back and forth

The hedgehog has two **rays**, which are invisible feelers. One points at the floor just ahead, and the other points forward. If there is no floor, or there is a wall, it turns around. This means you can put a hedgehog on any platform and it will patrol by itself.

### `acorn.gd`, `thorns.gd`, `tree_house.gd`

All three are an `Area2D`: a zone that notices when something enters. They differ only in what happens next: collect, hurt or finish the level.

### `level.gd`: setting up a level

When a level starts, this script counts the acorns and checks how big the painted area is. It uses that to stop the camera at the ends and to know when you have fallen. You can change a level as much as you like, and the script adjusts.

### `game.gd`: things shared by the whole game

When a level changes, everything in the old level is deleted. The score has to live somewhere else. `game.gd` is an **autoload**: Godot starts it first and never deletes it, so any script can use it by writing `Game`.

### The background

The far hills move slowly and the near trees move faster. This is **parallax**, as in [Jelly patrol](../jelly-patrol/README.md). In Godot, a `Parallax2D` node does it for you.

## Your turn: change a level

You do not need any code for this.

**Paint the ground**

1. In the **FileSystem** panel at the bottom left, open `levels` and double-click `level_1.tscn`.
2. In the **Scene** panel at the top left, click **Tiles**.
3. The **TileMap** panel opens at the bottom. Click one of the three tiles: grass, soil or branch.
4. Draw in the level with the left mouse button. Erase with the right button.
5. Save with Cmd + S, then press Play.

Squirrels can jump up through branches from below, but not through soil.

**Add an acorn**

1. In the Scene panel, open **Acorns** and click one of them.
2. Press Cmd + D to make a copy.
3. Drag the copy somewhere new. The counter at the top updates by itself.

Thorns and hedgehogs work the same way.

**What the squirrel can reach**

- It can jump up about 2 tiles.
- It can jump across a gap of about 3 tiles easily. 4 is very hard.

**Change how the squirrel moves**

1. Open `scenes/player.tscn` and click **Player**.
2. The **Inspector** on the right shows Speed, Acceleration, Jump Power and Fall Limit.
3. Try a Jump Power of 1100, save and play.

**Add a fourth level**

1. Right-click `level_3.tscn`, choose **Duplicate**, and name it `level_4.tscn`.
2. Change it however you like.
3. In `scripts/game.gd`, add this line to `LEVELS`, under the other three:

```gdscript
	"res://levels/level_4.tscn",
```

## Word list

| Word | Meaning |
|---|---|
| Autoload | A script that Godot starts first and keeps for the whole game |
| Collision shape | The invisible shape used to detect touches, also called a hitbox |
| Engine | Software that provides the parts most games need |
| Inspector | The panel that shows a node's settings |
| Node | A building block that does one job |
| Scene | A saved group of nodes |
| Signal | A message that says something happened |
| Tile | A small square picture used to build levels |
