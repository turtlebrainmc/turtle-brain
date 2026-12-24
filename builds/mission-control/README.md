# Mission Control (Server Room 2.0)

Built Dec 24, 2026 in the new Season 1 world (seed 18351876586460), north-west floor corner at 140 67 150.
World spawn 153 68 169, at the front door.

- `build_mission_control.mcfunction`: `execute positioned 140 67 150 run function turtlebrain:build_mission_control`
- `fix_monitors.mcfunction`: monitors placed by command stay 1 x 1, so this writes the 8 x 6 main screen and the two 3 x 5 side panels into their block data; restart the server after running it.
- `plant_trees.mcfunction`: oak and birch trees around the site.
- `seedhunt.sh`: tries new worlds until it finds flat plains near a forest.
- The old world (first Server Room) is in `~/backups/world-season1-serverroom-2026-12-24` on the mini PC.
