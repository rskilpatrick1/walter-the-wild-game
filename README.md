# Walter the Wild

[**Play Walter the Wild in your browser**](https://rskilpatrick1.github.io/walter-the-wild-game/)

Pick an adventure on the title screen.

- **1 · Run Home** follows glowing bear tracks through 14 stretches of woodland to Mom and Dad’s cottage. A clean run takes about a minute and a half.
- **2 · Tower Trail** winds through eleven stretches of forest and three rope bridges to a lakeside clearing. Follow the tracks through the gap between the apple barrels and stay in that lane. Jump the log to catch the kite by its tail. Each kite counts as a five-point star and flies at the lookout. You can finish with any number of kites. A clean run takes about 78 seconds.

## Play

Open the play link above in a WebGL 2 browser. The first load downloads roughly 40 MB. On phones and tablets, landscape orientation gives the clearest view of the trail.

For offline play on Windows, double-click **Play Walter.cmd** with Godot 4.7 installed as the `godot` command. To run from the editor, open `project.godot` and press **F5**. The scenery and characters appear when you play. The game runs offline.

| Action | Keyboard | Pointer or touchscreen |
| --- | --- | --- |
| Choose a trail | 1 or 2 | Press Run Home or Tower Trail |
| Start the first trail or replay the current one | Enter or Space | Press Run Home or Play again |
| Move or turn | ← and → or A and D | Swipe sideways |
| Jump | ↑, W or Space | Tap or swipe up |
| Duck | ↓ or S | Swipe down |
| Pause or resume | P or Esc | Use the pause and resume buttons |
| All sound | M | Sound switch while paused |
| Music and chase cue | N | Music switch while paused |

## On the trail

- Follow the sideways **Dodge!** arrow and the line of paw prints around boulders and stumps. They are too high to jump. Running into one stops Walter briefly, costs up to three tracks and sends him around the side. Both obstacles appear in the first two stretches. Some later obstacles leave only one lane open.
- Change lanes to avoid thorn bushes. Jump logs and streams. Duck under low branches. Press Jump as soon as the arrow appears to queue a jump, or time it yourself closer to the obstacle. On consecutive low branches, follow each new down arrow.
- At a turn, follow the sign and glowing paw prints. The direction keys choose a turn during the last 18 meters. Watch for glowing coyote eyes in the brambles at forks. You can correct a wrong turn. Miss the sign and Walter stumbles, then turns automatically.
- Polly leads the way. When the Great Wolf Owl dives, press Down once after the warning. Walter stays low until the owl passes. Major waves and leaves six stars. A coyote gives chase, a black cat runs ahead, and Polly returns to point out the destination.
- Bear tracks earn one point each. Stars earn five. A stumble costs up to three tracks and briefly protects Walter against another hit. His stars are safe.
- Each replay changes the route. Each trail’s best score is stored locally in `user://walter-best.cfg`, separately on each device or browser.

## Editing

- `route.gd` plans the turns, encounters, collectibles and hazards. Each stretch uses local coordinates, with forward along negative Z.
- `main.gd` manages the run, controls, camera, score and encounter timing. `walter.gd` handles lane changes, jumping, ducking and stumbles.
- `hud.gd` draws the menus, instructions and counters. `audio.gd` plays the bundled soundtrack and effects.
- `art/runner.gd` builds Walter. `art/hair.gd` shapes the swept locks and drives their response to stride, steering, takeoff and landing. `art/friends.gd` builds his parents and coordinates encounters. All three use `art/hand.gd` for palms, fingers, thumbs and wrist movement.
- `art/plumage.gd` models Polly and the owl and animates their wings. `art/wildlife.gd` builds the mammals and controls the cat’s bounding run and the coyote’s gallop. Their strides follow the distance traveled. The legs fold at the knee or elbow and again at the hock or wrist. The animals also react to hazards along their path. The seven stars on Major’s chest form the Big Dipper. He leaves six collectible stars on the path.
- `art/forest.gd`, `art/props.gd`, `art/log.gd`, `art/kit.gd`, `art/brook.gd` and `art/trail_fx.gd` create the scenery, obstacles and particles.
- `art/lookout.gd` builds the bridges, skyline, water tower and kites. `art/lake.gdshader` animates the water.
- The Compatibility renderer uses `paint.gdshader` for the trail surface, foliage and character lighting. `brook.gdshader` moves the current and shoreline foam. `clearance.gdshader` fades overhead props as they pass the camera. Godot regenerates the `.godot/` cache.

## Publishing the browser version

GitHub Pages serves the root of `main`. The root page opens the build in `web/`. The desktop project and web version use the same game code.

To refresh the build, install the Godot 4.7.2 export templates, open `project.godot`, and export the **Web** preset to `web/index.html` with debug disabled. Keep thread support off for Pages. Alternatively, run the following from the repository root with Godot on your path.

```sh
godot --headless --import
godot --headless --export-release Web web/index.html
```

Test the build using a local HTTP server, then commit the source and the updated `web/` files together. The original Three.js game is preserved in [the previous revision](https://github.com/rskilpatrick1/walter-the-wild-game/tree/28dd28d57d46bf089806b823b529120a2103d6b7).

## Credits

Built with [Godot](https://godotengine.org/) and original audio generated with Sound. See the [Godot and third-party notices](GODOT-NOTICES.txt) and the [SIL Open Font License](art/OFL.txt) for Lilita One by Juan Montoreano.
