NeoOS Automatic Update Add-on

1. Copy system/updater.lua and kernel/kernel.lua to the same paths on your NeoOS hard drive.
2. In VS Code edit system/updater.lua and replace YOUR_USERNAME/NeoOS-OC/main with your public GitHub user, repo, branch.
3. Upload your future releases as plain Lua files preserving the folders on that GitHub branch.
4. Create updates/manifest.txt on GitHub with:
version=5
gui/desktop.lua
apps/terminal.lua

The updater checks automatically at boot if an Internet Card is installed and HTTP is enabled. All files are downloaded and syntax-checked before any replacement. Updated modules activate on reboot.

IMPORTANT: No automatic update runs until you set your own GitHub URL. Only publish reviewed, trusted code because updates execute on the game computer.
The updater does not replace /init.lua or update itself. For kernel and bootloader major changes, install manually. This first version uses syntax checks, not cryptographic signatures. Keep a separate backup of your working NeoOS drive.
