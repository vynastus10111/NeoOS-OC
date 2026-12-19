NeoOS-OC v0.4 by Liam McConnell

STANDALONE OS INSTALLATION
==========================
This is a multi-file replacement for NeoOS v0.3.
Do not rename init.lua to main.lua. The standard Lua BIOS loads /init.lua.

1. In VS Code, open the NeoOS-v0.4 directory.
2. Keep the exact relative paths seen in this ZIP.
3. From OpenOS, mount a SEPARATE empty NeoOS hard drive.
4. Copy the contents of this project onto the ROOT of that drive.
   Example destination paths:
     /mnt/YOURDRIVE/init.lua
     /mnt/YOURDRIVE/kernel/kernel.lua
     /mnt/YOURDRIVE/gui/desktop.lua
     /mnt/YOURDRIVE/apps/files.lua
   Do not copy the outer NeoOS-v0.4 folder onto the drive.
5. Shut down, remove OpenOS boot media, leave NeoOS drive in place.
6. Boot using the standard Lua BIOS EEPROM.

TRANSFER OPTIONS
================
For lots of files, use an OC-compatible host filesystem integration or a
GitHub raw-file download script (Internet Card and enabled HTTP required).
Pastebin can transfer files individually but isn't ideal for whole folders.

FEATURES
========
* Custom /init.lua loader, no OpenOS dependencies
* Separate kernel, filesystem driver, event loop, widgets and desktop
* Movable windows: drag window title bar on touch screen
* Multiple windows can remain open; click to focus, [X] to close
* Files, terminal, calculator, notes, settings, system info
* 3 themes, persist theme settings to /neoos.cfg
* Task registry for open apps (cooperative, not preemptive multitasking)

IMPORTANT
=========
This project runs on the ORIGINAL OpenComputers Lua BIOS environment.
It has not been tested in a live Minecraft OpenComputers machine.
The filesystem API is accessed using raw component.invoke(), not OpenOS.
Recommended: tier 3 GPU/screen; sufficient RAM; 80x25 if supported.
Do not delete your working OpenOS installation while testing.
