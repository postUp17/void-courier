# Void Courier

An endless 3D runner in Godot 4. Run around a blue tunnel that changes shape from level to level and see how far you can get. Jump or steer around open gaps. You can cross one cracked slab safely, then jump or steer away from a second one in a row. Each footstep deepens the cracks. After a short delay, the slab breaks into pieces and falls into space. A second cracked slab in a row breaks faster. A fall restarts at the beginning of the current level.

Every ten levels unlocks a playable courier with a different movement power. Personal bests for level and distance are saved between runs. Choose Practice under **Mode Type** to test your selected courier without affecting those records. Try the new courier, keep your current one, or return to Relay. In every Endless run, Level 10 equips Speed and the skateboard, and Level 20 equips Kite and the high jump. You can also switch unlocked couriers in Settings. Other courier unlocks carry over. A fresh run starts without the skateboard or Kite’s jump. A retry keeps the gear earned in the current run.

Open the project in Godot 4 and click **Run Project** or press **F5**. Choose **Troll Level** or **Rage Baiting One** under **Mode Type** to start either challenge at Level 1, then click **Play Game**. Every level counts down to a surprise drawn from ten different outcomes per mode. All ten are shuffled and seen once before the mode reshuffles. Troll Level plays tricks with the bridge, and Rage Baiting One drops parts of the narrow course in different patterns. Troll trapdoors are exclusive to Troll Level. Endless adds split routes at Level 4, a full tunnel spiral at Level 5, staggered jumps at Level 6, crumbling stairs at Level 7, and side switches at Level 8. These layouts return in different forms as you advance. Wall Run levels favor steering, Jump Circuit levels string jumps together, Rage Baiting One combines narrow routes and fast jumps.

| Key | Action |
| --- | --- |
| Enter or Space | Start |
| Left / Right or A / D | Move around the tunnel |
| Space, Up, or W | Jump |
| R | Start a fresh run |
| Escape | Return to the title screen during a run |
| 1 / 2 / Enter | Try the new courier, use Relay, or keep your current courier |

Open **Settings**, enter `I_LOVE_STAR_WARS`, and press **Enter** to activate Outer Sector, a space-opera theme with a starship, a ringed planet, recolored tunnel panels, and its own soundtrack. Anakin Skywalker is the default theme character. Use **The Dark Side** on the title screen to switch to Darth Vader, or **Return to the Light** to switch back.
To restore the original look and sound, choose **Back to Normal** in **Settings**.

Enter `I_LOVE_ZELDA` in **Settings** for **Moonlit Wilds**. Use the character button to switch between the Woodland Ranger and Moonlit Princess.

Use `I_LOVE_BEN_10` for **Alien Outpost**. Press **T** during a run or choose **Transform** on the menu to cycle between Ben 10, XLR8, and Alien X. The different themes each have their own course layouts.


## Storybook Terrace

Enter one of these codes in **Settings** to open the Lantern Walk map as that character.

| Character | Code |
| --- | --- |
| Aladdin | `I_LOVE_ALADDIN` |
| Hercules | `I_LOVE_HERCULES` |
| Milo Thatch | `I_LOVE_MILO_THATCH` |

Once in Storybook Terrace, use the character dropdown on the home menu to switch between them.

Enter `I_LOVE_MOOGIE` in **Settings** to visit Moogie Hollow and switch between Moogie and Velvet Moogie. After their unlocks, Speed is required for the long-gap courses starting at Level 11, and Kite is required for the high-barrier courses starting at Level 21.

Each playable character has a named map with a distinct tile layout. A mid-run character change applies its map at the next level, and retrying keeps the current level’s layout.

Earning and equipping a superpower triggers a short burst around the runner and changes the regular track color. Fresh runs restore the theme’s usual track color.

Every even level has one to three floor booster or penalty pads. Step on a pad to activate it, or jump over it to avoid it. Boost pads increase speed, Spring boosts a jump, Grip improves steering, Air Brake slows the runner, and Jump Lock temporarily blocks jumping.

The tunnel starts square, rounds out on Level 2, becomes pentagonal on Level 3, and returns to square on Level 4. Triangle and heptagon tunnels appear later, and older shapes recur as levels get harder. The tunnel morphs through solid transition sections, and the runner settles on flat faces.

Every flat face is one walkable column. Steering moves from one face to the next, with no separate corner columns.
