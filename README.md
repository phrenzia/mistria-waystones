# Mistria Waystones

A network of waystones for Fields of Mistria. Walk into an area once, and you can travel back to it from anywhere.

Made for game version **1.0.9**. This is an early version: tested outside the game, not yet played through.

There are two buttons by the right side of the hotbar:

| Button | Key | What it does |
| --- | --- | --- |
| House | SHIFT+L | Takes you straight to your front door |
| Waystone | L | Opens the list of places |

You can also stand on any waystone in the world to open the list. When someone or something else is right beside you, talking to them or picking it up comes first.

## The stones

There's one in each main area: your farm, Mistria, the Eastern Road, the Narrows, Sweetwater Farm, the beach, the mines entrance, the Western Ruins, the Summit and the Deep Woods. They lie flat, so nobody trips over them.

- Your farm is always open. The others open once you've walked there yourself. Seeing a place in a story scene doesn't count.
- Places you visited before adding the mod are open from the start. For the mines entrance, you need to have been down in the mines.
- Places you haven't found yet show as "???".

## When you can't travel

- While riding or swimming, during scenes, or just before 2:00am.
- From the seal rooms and other story rooms deep in the mines. Normal mine floors are fine.
- To the Summit on the day of the Shooting Star Festival, because the walk up starts the festival.

Travelling is free. It uses the game's own teleport.

## Your save

The mod doesn't change your save. The places you've found are kept in `mod_data\waystone`. Keys and buttons can be changed in `mod_data\waystone\waystone.json` while the game is closed.

## Install

You need MOMI, the [Mods of Mistria Installer](https://github.com/Garethp/Mods-of-Mistria-Installer/releases), 0.19.0 Beta 1 or newer. Close the game, copy the `waystone` folder into the `mods` folder in the game's folder, and run MOMI. Keep the name `waystone`.
