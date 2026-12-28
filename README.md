# KOJI XZ HUB

## What runs

This is a local Roblox Studio HUD for a place you control. Use either the model or the standalone LocalScript. The HUD runs on the client. It has no remote calls or network code. The 15 tabs use only the supplied Update 11 Part 1 lists. The lists have not been independently verified.

- The three Sea buttons switch the catalog. Sea 3 is selected initially. The preview does not establish the current Sea, player level or unlocks.
- Choose a material and add it to the current Sea's queue. Switch Seas to view separate queues. Repeated entries are rejected. Queue and preference data last for the open session.
- Enable the local indicators in Main Farm, Material or Boss. The Smart Activity Manager allows one local tracker at a time by default. Boss Live has a separate manual interval timer for entries with a known duration. Its elapsed state does not confirm a spawn.
- Stop All cancels local tracking and timers. It preserves queues and display preferences. Changing Sea stops tracking and the timer to prevent stale information.
- Drag the left side of the title bar. Use Tabs on compact screens. Use Right Shift or the minus button to minimize. Use X to unload.
- Entries marked **Integration Required** are inactive. These include farming, live boss detection, combat, server travel, stats, ESP, movement, purchases and webhooks.

## အဆင့် ၅ ဆင့်

1. ZIP ကို Android ရဲ့ Download folder မှာ သိမ်းပါ။ Termux မှာ `termux-setup-storage` ကို run ပြီး storage access ပေးပါ။ ပြီးရင် `pkg install -y git gh unzip` ကို run ပါ။
2. Termux မှာ `unzip -n ~/storage/downloads/Koji-XZ-Hub-U11P1.zip -d "$HOME"` ကို run ပါ။ အရင်က အမည်တူ folder ရှိရင် အသစ်တစ်ခုထဲ ဖြည်ပါ။
3. `cd ~/Koji-XZ-Hub-U11P1` ပြီးရင် `bash termux-upload.sh --private` ကို run ပါ။ GitHub public repo လုပ်ပြီး raw URL လိုရင် `--private` နေရာမှာ `--public` ထည့်ပါ။ Repo နာမည် ပြောင်းချင်ရင် နောက်ဆုံးမှာ နာမည်အသစ် ထည့်နိုင်ပါတယ်။
4. GitHub login လုပ်ပြီး ပြထားတဲ့ account နဲ့ repo visibility ကိုစစ်ပါ။ `yes` လို့ရိုက်မှ repo အသစ်ဖန်တီးပြီး upload လုပ်ပါမယ်။ Public repo ဆိုရင် main script ရဲ့ raw URL ကို ပြပေးပါမယ်။
5. Roblox Studio မှာ ကိုယ်ပိုင် place ကိုဖွင့်ပြီး Explorer ထဲက StarterPlayer > StarterPlayerScripts မှာ KojiXZHub.rbxmx ကို Insert from File နဲ့ ထည့်ပါ။ Play နှိပ်ပါ။ Model မသုံးရင် LocalScript အသစ်ထဲ main script အကုန်ကူးထည့်ပြီး Play နှိပ်နိုင်ပါတယ်။

## Local loader

The one-line loader enables a sibling LocalScript named koji_xz_hub. The model already contains both scripts. For manual two-file setup, put the two LocalScripts in one folder under StarterPlayerScripts. Start the main script disabled and the loader enabled. The standalone main script can also run on its own when enabled.

The requested HTTP loader is incompatible with the standard Roblox client API. This package does not fetch or execute code from a URL. It does not include a Delta integration. Neither Roblox Studio Play nor a live King Legacy session was available for verification.

## GitHub helper

The upload helper runs only when you start it. It creates a new repository named koji-xz-hub by default. It stages only the following files at the repository root.

- koji_xz_hub.lua
- loader.lua
- KojiXZHub.rbxmx
- README.md
- TESTS.txt
- termux-upload.sh

It never pushes to an existing checkout. If a previous attempt created a .git directory, inspect that attempt before creating a fresh folder. Do not put tokens or passwords in the scripts.

The preview folder contains layout simulations from a Luau test harness. Fonts and engine behavior can differ in Studio. The source listing and preview images are included only in the ZIP.

## References

- [Roblox script capabilities](https://create.roblox.com/docs/scripting/capabilities)
- [Instance lookups](https://create.roblox.com/docs/reference/engine/classes/Instance)
- [Script locations](https://create.roblox.com/docs/scripting/locations)
- [GitHub CLI repository creation](https://cli.github.com/manual/gh_repo_create)
