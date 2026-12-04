# Level DSL (scripts/levels/world{1,2,3}.gd)

Each level is a Dictionary built by a static func and appended in `levels()`. World coordinates, metres, +Y up. The base slab top is y=0, kill plane y=-1.2. Keep the machine within roughly x,z in [-6,6], y in [0,5]. Marble radius 0.2, track half-width 0.32 (inner), gravity 8.

```
{id, world, name, objective, difficulty(1-5), par_moves,
 start:{pos:[x,y,z]}            # marble centre, held until Release; put it ON a track floor: y = floor_y + 0.21. optional "nudge":[vx,vy,vz]
 goal:{pos:[x,y,z], r:0.5}      # pos = cup RIM centre; cup is 0.55 deep, rim radius r+0.25. Win = marble rests inside cup 0.35s.
                                # Track end should be ~0.15-0.3 ABOVE the rim and the cup centre ~0.6-0.9 beyond the track end.
 parts:[static parts], mechs:[mechanisms], gems:[[x,y,z]...] (marble centre height, within 0.4 of the path),
 hints:[3 strings, progressive], hint_mechs:[[ids],[ids],[ids]], solution:[steps]}
```
Stars: 1 = win, 2 = moves <= par_moves, 3 = all gems. Moves = player taps on mechanisms (Release is not a move).

## Static parts (`t`)
- `track`: `{t:"track", pts:[[x,y,z(,radius)]...], style, r:0.9 (default corner radius), rail:"both|left|right|none", tube:bool, tube_r:0.36, hw, support:true}` pts are FLOOR centre-line points (floor surface y). Horizontal corners are filleted, heights interpolated+smoothed. Slope ~0.1-0.35 rolls well; flat tracks stall. Gaps: leave a gap between track ends to make jumps; tubes (`tube:true`, style irrelevant) enclose the marble (good for drops and loops).
- `plate`: `{t:"plate", pos:[x,y,z] top centre, size:[sx,sz], dir:[dx,dz]|rot:deg, rails:"nsew" subset, open:{side:[a,b]}, style, thick}` flat pad (local +X = dir, "n" = -z side).
- `block`: `{pos:centre, size:[x,y,z], rot, style}` solid wall/ramp block. `post`, `bumper` (`pos` = bottom centre, r, h), `gateframe` (`pos` floor centre, dir, width, height, style).
Styles: World1 `turq mint cream coral wood wood_dark`; World2 `rose pink sky sky_deep icing tile_pink tile_cream`; World3 `ivory teal brass brass_dark copper steel darkwood`; also `glass`, `rubber`, `chrome`.

## Mechanisms (`mechs`), each has a unique `id`
- `mover` kinematic body. `parts:[part defs in WORLD coords at pose 0 (track/plate/block/gatebars)]`, `pivot:[x,y,z]` (rotation centre, also body origin), then either `poses:[{p:[dx,dy,dz], r:[rx,ry,rz deg]}...]` (state i = poses[i], pose 0 is the initial) or `spin:[rx,ry,rz deg], steps:n` (cycles; each step rotates by spin about the pivot; turntables). Driven by `tap:true` (state+1 each tap, wraps) and/or `sources:[ids]` (state = max of the source values; `rule:"all"` takes the min, `"sum"` sums). `dur` seconds (0.9), `snap:true` overshoot-settle, `hold:sec` auto-returns to state 0 after a tap, `sound:"gate|slide|lift|turntable"`, `pick:[x,y,z]` indicator position. Euler order YXZ, degrees. Rotating about Z with pivot on a track end makes a drawbridge/seesaw/tilting lift cradle.
  - Gate: static `gateframe` part + mover with `gatebars` part and poses [{p:[0,0,0]},{p:[0,1.3,0]}].
  - Lift: mover whose parts are a `plate` (with rails on 3 sides) poses [{p:[0,0,0]},{p:[0,H,0]},{p:[0,H,0],r:[0,0,-14]}] (tilt at top to roll out); the marble rides it.
  - Turntable/diverter: `spin:[0,90,0], steps:4` with a `track` part whose pivot is its centre; or poses with y rotation.
- `switch`: `{t:"switch", id, kind:"lever|button|dial", pos:[x,0,z] (stands on the base or give y), targets:[mech ids], states:2, values:[v0,v1..] (value sent per state), timer:sec (reverts to 0 after sec)}`. Each tap = 1 move; sends the state value to every target's `set_input`.
- `conveyor`: `{t:"conveyor", id, pos top centre, size:[len,wid], dir:[dx,dz], speed:1.8, rails:"nsew", sources:[ids]? (off unless input>0), style}`.
- `kicker`: `{t:"kicker", id, pos:[x,y,z] pad top, dir, power:5.5, lift:2, tap:true | sources}` launches a marble resting on it.
- `magnet`: `{t:"magnet", id, pos:[x,y,z], radius:1.6, strength:14, tap:true (toggle) | sources, on:false}` pulls the marble.
- `seq`: `{t:"seq", id, pos:[x,y,z] lamp row, order:[switch ids], targets:[ids]}` outputs 1 once its sources are pressed in order (a wrong press resets). Switch ids put in `order` must list `seq` id in their `targets`.

## Solution script
`[{"a":"tap","id":"lever"},{"a":"wait","t":1.0},{"a":"release"}]`. `wait` is simulated seconds. All taps must be valid mechanism ids. Solutions are executed by `LevelRuntime.run_script` and must reach the cup with all gems collected as well if a gem is listed (a solution that also collects the gems is required; moves counted must be <= par_moves for the 3-star path).

## Validation
`godot --headless --fixed-fps 120 --path . --script tests/validate_levels.gd -- ids=2,3` -> each level must print WIN, idle `ok` (releasing with no taps must NOT win), jitter `ok` (+-0.12s timing), moves<=par, all gems. Screenshot: `tools/shot.sh res://tests/level_shot.gd /tmp/x.png 540x960 <id> sim=<seconds> yaw=.. pitch=.. dist=..` (sim runs the solution for that long first), then view the PNG. Level 1 in world1.gd is the reference.
