# Piano mic bar

End brackets for a microphone bar across a Yamaha U1 upright piano. The bar is
a wooden closet rod; a printed bracket on each end hooks over the top edge of a
side panel, lined with rubber, and the lid still closes on top. Two AKG C414s
in H85 shock mounts screw onto printed collars that slide along the rod and
lock with a thumbscrew. `stud_angle` sets which way the mic bolt points
(0 is straight down, 90 toward the front) and `thumb_angle` the thumbscrew;
the defaults are down and toward the back.

## Files

The 3MF plates are sized for a 33.0 mm rod. Each collar set includes a collar,
a mic bolt, an M8 thumbscrew and a nut.

| Print    | U brackets                                 | Mic collar sets                       |
| -------- | ------------------------------------------ | ------------------------------------- |
| Test fit | [One bracket](piano-mic-bar-parts.3mf)     | [One set](piano-mic-bar-collar.3mf)   |
| Full bar | [Two brackets](piano-mic-bar-brackets.3mf) | [Two sets](piano-mic-bar-collars.3mf) |

- `piano-mic-bar.scad` — source. `view` switches between `assembly`,
  `exploded`, `section` (cut through a bracket, looking from the front) and
  `print`. In print view, set `part` to `bracket` or `collar` and `copies` to 1 or 2.
- `piano-mic-bar.usdz` — the bar in the piano's side panels, lid hidden, for
  AR Quick Look. `piano-mic-bar-exploded.usdz` — the same, pulled apart.
- `piano-mic-bar-parts.usdz` — the bracket print plate;
  `piano-mic-bar-collar.usdz` — the collar print plate.
- The `.stl` files are the same views, for viewing on GitHub.

## Measurements

From the piano: side panels 23 mm thick at the top edge, 1430 mm apart inside,
the lid overhangs them by 1/2 in, and there's 100 mm of room below the edge.
The case depth, lid thickness and the bar's position front to back in the
model are for the picture only.

The rod is an Everbilt oak closet rod, sold as 1.3 in. **Measure it** and set
`rod_d` before the final print; the cup has 0.3 mm of clearance per side.

## Printing

- One bracket is 57 × 65 × 38 mm; two side by side are 120 × 65 × 38 mm.
  Either fits an A1 mini. PLA.
- Each bracket prints on its side, so the U's profile is in the bed plane.
- The rod's socket is a round hole lying horizontally, so it needs supports
  along its top. Use tree supports, on build plate only, so none end up in the
  U's opening.

- Print the collar with the rod's axis vertical. Check the roofs of the bolt
  and nut pockets and the horizontal holes in the slicer preview. Test one
  set for sag and thread fit before printing both.
- The mic bolt (5/8"-27, 12.7 mm of thread like a commercial stud) and the
  thumbscrew (M8) print head down so their threads come out round. Fine
  layers (0.12 mm) help the 5/8"-27's 0.94 mm pitch. If the H85 binds or is
  loose, change `thread_clearance` (0.15 mm) and reprint just the bolt.

## Hardware

- 2 × #8 × 1-1/2 in flat-head (82°) wood screws.
- 1/16 in rubber sheet (Everbilt packaging sheets) and contact cement.

## Assembly

1. Cut the rod to the inside width minus 11.4 mm (1418.6 mm for 1430 mm). Measure
   the inside width where the bar will sit, front and back, and cut 1–2 mm
   short; the rubber takes up the gap. The `assembly` view echoes the length.
2. Drill a 1/8 in pilot hole in the centre of each end of the rod.
3. Drop the mic bolt's head into the pocket inside each collar's bolt lug, so
   the thread comes out through it, and the nut into the pocket in the
   thumbscrew lug. Slide the collars onto the rod; the rod holds both in, and the hex
   pockets stop them turning. Screw the thumbscrew into the nut from outside.
4. Push a bracket onto each end and screw through the countersunk hole into
   the rod. The two brackets are the same part, turned 180° to each other.
5. Cut and glue the rubber, all 38.4 mm wide (along the panel), per bracket:
   - on top of the U: 32.4 mm
   - inside the U's top, on the panel's edge: 26.4 mm
   - inside the outer leg: 15 mm
   - inside the inner leg, over the screw head: 61 mm
6. Lower the bar in so both U's hook over the side panels. The closed lid
   sits 5.2 mm higher, on the brackets.
