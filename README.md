# 🏓 Ping Pong Arena

A two-player console-based Ping Pong game developed in **MASM Assembly Language** using the Irvine32 library as a Computer Organization and Assembly Language (COAL) semester project.

## 🎮 Project Overview

Ping Pong Arena is a two-player game in which players control paddles to hit a moving ball and score points. The game includes multiple difficulty levels, a countdown timer, score tracking, and match history.

## ✨ Features

- Two-player local gameplay
- Three difficulty levels: Easy, Medium, and Hard
- Keyboard-controlled paddles
- Real-time ball movement and collision detection
- Score tracking and a 60-second match timer
- Match history recording
- Persistent match history stored in a text file
- Option to replay or exit after a match

## 🕹️ Controls

|    Key     |           Action          |
|    ---     |            ---            |
|     W      | Move Player 1 paddle up   |
|     S      | Move Player 1 paddle down |
|  Up Arrow  | Move Player 2 paddle up   |
| Down Arrow | Move Player 2 paddle down |
|    ESC     | Exit the game             |

## 🛠️ Technologies Used

- MASM Assembly Language
- Irvine32 Library
- Microsoft Visual Studio
- Windows API (`GetTickCount`)

## 📁 Project Structure

|      File      |                       Description                       |
|      ---       |                           ---                           |
| `maingame.asm` | Main menu, game flow, input handling, and timer.        |
| `display.asm`  | Game screen, paddles, ball, score, and timer display.   |
| `game.asm`     | Ball movement, collision handling, and score recording. |
| `history.asm`  | Match history management and file handling.             |

## ▶️ How to Run

1. Open the project in Microsoft Visual Studio.
2. Ensure MASM and the Irvine32 library are configured.
3. Build the project.
4. Run the generated application.

## 📸 Screenshots

### Main Menu
![Main Menu](screenshots/main-menu.png)

### Gameplay
![Gameplay](screenshots/gameplay.png)

### Match History
![Match History](screenshots/match-history.png)

## 👩‍💻 Developer

**Student ID:** 01-134251-103

**Project Type:** Individual Academic Project

**Course:** Computer Organization and Assembly Language (COAL)

---

*Developed as part of the COAL academic project.*
