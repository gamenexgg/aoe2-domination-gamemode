# Domination: Age of Empires II: DE custom game mode

Domination is a faster-paced Age of Empires II: Definitive Edition game mode by Gamenex. It stays close to the classic Random Map experience and mixes in Regicide and Capture Points: players hold locations to earn points, while protecting a King. It is designed especially for 2v2 and 3v3 team games and rewards risky plays and snipes.

Full rules: [gamemode.md](gamemode.md)

## TL;DR

- 6 villagers instead of 3 villagers for every map
- A King in every Town Center at the start of the map; if the King dies, the player loses
- Capture Points, locations which have to be captured, add points to a per-player/per-team counter. If a predefined number is reached, the player (or team) wins

## Project layout

| Path                            | Content                                                                               |
| ------------------------------- | ------------------------------------------------------------------------------------- |
| `gamemode.md`                   | Game mode definition                                                                  |
| `scripts/domination.xs`         | All game logic: villagers, King, hut, capture points, scoring, victory, score display |
| `scripts/Arabia_Domination.rms` | Arabia with Domination capture points (reference implementation)                      |

Lobby settings: Random Map, Victory **Conquest** (disables relic and wonder victories). Nomad starts are not supported.

## How to set up a map for Domination

A map has to provide the capture points: one Gaia `FLAG_A` per point (1-4), on raised, unbuildable ground.

1. Copy `scripts/domination.xs` next to your `.rms` file (or into the mod's `resources/_common/xs`)
2. Paste **Block 1** at the top of the RMS and pick the layout and look
3. Paste **Block 2** at the end of `<LAND_GENERATION>`, after `create_player_lands`
4. Paste **Block 3** at the end of `<TERRAIN_GENERATION>`
5. Paste **Block 4** at the start of `<OBJECTS_GENERATION>`, before any other object
6. Add `avoid_actor_area 9100` to your own `create_object` blocks that could land in the middle (resources, decoration). Maps using the official includes are covered by the `*_CAA_A` lines in Block 4

### Block 1 - settings (top of the script)

```rms
#includeXS domination.xs

#define DOMINATION_POINTS_2                  /* DOMINATION_POINTS_1, _2, _3 or _4 */
#const DOMINATION_POINT_LOOK 24              /* visible terrain of the capture points (24 = ROAD) */
#const DOMINATION_POINT_OFFSET 12            /* % from the centre, layouts with 2 and 4 points */
#const DOMINATION_POINT_OFFSET_WIDE 15       /* % from the centre, layout with 3 points */
#const DOMINATION_POINT_TERRAIN 40           /* rock: walkable, not buildable */
#const DOMINATION_POINT_SIZE 7
#const DOMINATION_STEP_1_SIZE 4              /* height 1 at 5 tiles from the centre */
#const DOMINATION_STEP_2_SIZE 3              /* height 2 from 4 tiles inwards */
```

### Block 2 - lands (end of `<LAND_GENERATION>`)

Placed after the player lands so no player base can paint over a point. Layouts are point-symmetric around the map centre.

```rms
if DOMINATION_POINTS_1
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_POINT_SIZE set_circular_base land_position 50 50 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_1_SIZE set_circular_base base_elevation 1 land_position 50 50 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_2_SIZE set_circular_base base_elevation 2 land_position 50 50 land_id 9100 }
elseif DOMINATION_POINTS_2
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_POINT_SIZE set_circular_base land_position 50 (50 - DOMINATION_POINT_OFFSET) }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_1_SIZE set_circular_base base_elevation 1 land_position 50 (50 - DOMINATION_POINT_OFFSET) }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_2_SIZE set_circular_base base_elevation 2 land_position 50 (50 - DOMINATION_POINT_OFFSET) land_id 9100 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_POINT_SIZE set_circular_base land_position 50 (50 + DOMINATION_POINT_OFFSET) }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_1_SIZE set_circular_base base_elevation 1 land_position 50 (50 + DOMINATION_POINT_OFFSET) }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_2_SIZE set_circular_base base_elevation 2 land_position 50 (50 + DOMINATION_POINT_OFFSET) land_id 9100 }
elseif DOMINATION_POINTS_3
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_POINT_SIZE set_circular_base land_position 50 50 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_1_SIZE set_circular_base base_elevation 1 land_position 50 50 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_2_SIZE set_circular_base base_elevation 2 land_position 50 50 land_id 9100 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_POINT_SIZE set_circular_base land_position 50 (50 - DOMINATION_POINT_OFFSET_WIDE) }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_1_SIZE set_circular_base base_elevation 1 land_position 50 (50 - DOMINATION_POINT_OFFSET_WIDE) }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_2_SIZE set_circular_base base_elevation 2 land_position 50 (50 - DOMINATION_POINT_OFFSET_WIDE) land_id 9100 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_POINT_SIZE set_circular_base land_position 50 (50 + DOMINATION_POINT_OFFSET_WIDE) }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_1_SIZE set_circular_base base_elevation 1 land_position 50 (50 + DOMINATION_POINT_OFFSET_WIDE) }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_2_SIZE set_circular_base base_elevation 2 land_position 50 (50 + DOMINATION_POINT_OFFSET_WIDE) land_id 9100 }
elseif DOMINATION_POINTS_4
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_POINT_SIZE set_circular_base land_position 50 (50 - DOMINATION_POINT_OFFSET) }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_1_SIZE set_circular_base base_elevation 1 land_position 50 (50 - DOMINATION_POINT_OFFSET) }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_2_SIZE set_circular_base base_elevation 2 land_position 50 (50 - DOMINATION_POINT_OFFSET) land_id 9100 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_POINT_SIZE set_circular_base land_position 50 (50 + DOMINATION_POINT_OFFSET) }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_1_SIZE set_circular_base base_elevation 1 land_position 50 (50 + DOMINATION_POINT_OFFSET) }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_2_SIZE set_circular_base base_elevation 2 land_position 50 (50 + DOMINATION_POINT_OFFSET) land_id 9100 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_POINT_SIZE set_circular_base land_position (50 - DOMINATION_POINT_OFFSET) 50 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_1_SIZE set_circular_base base_elevation 1 land_position (50 - DOMINATION_POINT_OFFSET) 50 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_2_SIZE set_circular_base base_elevation 2 land_position (50 - DOMINATION_POINT_OFFSET) 50 land_id 9100 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_POINT_SIZE set_circular_base land_position (50 + DOMINATION_POINT_OFFSET) 50 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_1_SIZE set_circular_base base_elevation 1 land_position (50 + DOMINATION_POINT_OFFSET) 50 }
    create_land { terrain_type DOMINATION_POINT_TERRAIN number_of_tiles 0 base_size DOMINATION_STEP_2_SIZE set_circular_base base_elevation 2 land_position (50 + DOMINATION_POINT_OFFSET) 50 land_id 9100 }
endif
```

### Block 3 - look (end of `<TERRAIN_GENERATION>`)

Keeps the unbuildable rock underneath and shows `DOMINATION_POINT_LOOK` on top.

```rms
create_terrain DOMINATION_POINT_LOOK
{
    base_terrain DOMINATION_POINT_TERRAIN
    land_percent 100
    number_of_clumps 512
    terrain_mask 1
}
```

### Block 4 - flags (start of `<OBJECTS_GENERATION>`)

```rms
/* Keeps the official includes' resources, animals and relics out of the points */
#const FORAGE_BUSH_ADDITIONAL_CAA_A 9100
#const GOLD_SECONDARY_CAA_A 9100
#const GOLD_TERTIARY_CAA_A 9100
#const GOLD_ADDITIONAL_CAA_A 9100
#const STONE_SECONDARY_CAA_A 9100
#const STONE_TERTIARY_CAA_A 9100
#const STONE_ADDITIONAL_CAA_A 9100
#const HERDABLE_CAA_A 9100
#const HERDABLE_ADDITIONAL_CAA_A 9100
#const HUNTABLE_CAA_A 9100
#const HUNTABLE_ADDITIONAL_CAA_A 9100
#const HUNTABLE_SMALL_CAA_A 9100
#const HUNTABLE_SMALL_ADDITIONAL_CAA_A 9100
#const LUREABLE_CAA_A 9100
#const LUREABLE_ADDITIONAL_CAA_A 9100
#const FURBEARER_CAA_A 9100
#const FURBEARER_ADDITIONAL_CAA_A 9100
#const PREDATOR_CAA_A 9100
#const STRAGGLER_CAA_A 9100
#const RELIC_CAA_A 9100
#const RELIC_CENTRAL_CAA_A 9100

create_object FLAG_A
{
    place_on_specific_land_id 9100
    set_gaia_object_only
    max_distance_to_players 0
    actor_area 9100
    actor_area_radius 10
}
```

Notes:

- RMS keeps the first definition of a name: if your map already defines one of the `*_CAA_A` constants, keep yours and add `avoid_actor_area 9100` to that object instead
- The XS turns every Gaia `FLAG_A` into a capture point (max. 4). Don't use `FLAG_A` as decoration on Domination maps. Without any `FLAG_A`, the map centre becomes the only capture point
