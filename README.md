# Family Magical Adventure

A landscape, offline Godot 2D platformer. Follow a family of nine as they restore the crystals across three worlds.

## Play

Choose Taleen (تالين), Lulu (لولو), Iyad (اياد), Bijad (بجاد), Ziyad (زياد), Jawad (جواد), Yazan (يزن), Jojo (جوجو), or Jouri (جوري). All nine are available immediately and can play every world.

1. Open `project.godot` in **Godot 4.4.1** (standard edition, not .NET). Let it import, then press **F5** to start the game.
2. From the main menu choose **Choose character**. Use **Previous** and **Next** to browse, select a character, then choose **Continue**. **Play** skips the picker and uses your saved character. Pick a world and **Start level**.
3. Move with **A/D** or **←/→**. Jump with **Space**, **W**, or **↑**, then press again in the air to double jump. **Esc** pauses. On phones use the two buttons on the left to move and the button on the right to jump.
4. Find three crystals and the gate key in each world. Coins and three stars per world are optional. Hit a monster from above to defeat it and bounce. Touching it from the side or falling sends you back to the last checkpoint, without losing your collected items for that run.

### Worlds

| World | Level | How to open |
| --- | --- | --- |
| The Enchanted Forest | The Lantern Trail: the original forest, moving platform and hidden hollow | Open at the start |
| Moonstone Caverns | The Echoing Steps: glowing caverns, stepped ledges and upper side paths | Restore The Lantern Trail |
| Cloudtop Gardens | Islands in the Wind: floating gardens and aerial gaps | Restore The Echoing Steps |

The game remembers your character, completed levels, per-world stars, unlocked worlds, lifetime coins, unlocked items and audio settings. It does not save mid-level position between launches. Original v1 saves still load. If the forest is already marked complete, Moonstone Caverns opens without replaying it. All characters use the same controls and share progress. No sign-in or network is needed.

## Android

- The separately provided **Family Magical Adventure (Test)** APK is a side-by-side **ARM64 debug build** for a compatible Android device. Its application ID is `com.familymagicaladventure.game.characterpreview`, separate from the original game so it does not overwrite the original install. Keep the original app to keep its local progress. The test app starts with its own save. This is not a production or Play Store release. The bundled template declares minimum Android API 21 and target API 34. No hardware compatibility below our actual test coverage is promised.
- Install Godot **4.4.1 export templates**, JDK 17, and Android SDK platform-tools, platform 34 and build-tools 34.0.0. In **Editor Settings → Export → Android**, configure the Java SDK, Android SDK and local debug keystore (Godot can generate one for you).
- Use **Project → Export → Android → Export Project**. Command line: `godot --headless --path . --export-debug Android FamilyMagicalAdventure.apk`.
- For a production build, configure your own release signing key in the Android export preset or the signing environment variables (`GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER`, `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`). No key is included in this source. Version, ARM64 and bundle/application ID `com.familymagicaladventure.game` are set in `export_presets.cfg`. For distribution through a store, use the store's current SDK, bundle, signing, and release requirements; this preset exports an APK for device testing.

## Modify

- `game/hero_roster.gd` lists the playable profiles. `resources/characters/toota.tres` is Taleen's profile, with the legacy `toota` internal ID retained for save compatibility. The other heroes use their named resources in `resources/characters/`. The picker can page through the roster when more profiles are added. Each points to its own scene, portrait, poses, outfit ID and movement settings.
- `game/player.gd` owns movement, jump windows and the pose state machine. `game/puppet.gd` plays each hero's own assets. Taleen keeps her existing walk and run cycles. Each new hero's walk and run loops use eight frames each, made by deforming the supplied walk and run poses. Other states use the matching source pose or a shared pose with translation, rotation, squash/stretch or tint. These are not hand-drawn frame-by-frame sequences.
- `game/terrain.gd` owns the forest terrain and `game/biome_terrain.gd` draws the new caverns and floating gardens. `game/adventure_maps.gd` catalogs maps and holds new layouts. The shared `game/forest.gd` scene assembles each map from reusable pickups, waypoints and monsters. `game/app.gd` owns screen flow and HUD. Progress and audio are independent autoloads.
- The MIT-licensed SlayHorizon demo was the baseline. The event bus is retained and extended; the demo's resource-based character design, grounded/airborne state model, Area2D pickup handling, and moving platform idea are carried forward and refit to this scene. Its grid camera gives way to continuous follow; its sample levels, pixel assets, music, and web-export files are not shipped.

See `ASSETS.md` for credits and `TESTING.md` for verification and remaining limits.
