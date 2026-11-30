# Nespresso Vertuo capsule storage system

A parameterized OpenSCAD design for wall-mounted or freestanding Vertuo pod storage. Choose a layout, set the number of pods and tracks, and size the stand to suit your space. The four-sided stand can also surround stored Nespresso pod boxes in its open center.

[Open the OpenSCAD model](Nespresso%20Vertuo%20capsule%20storage%20system.scad)

**Keep the pod rim dimensions unchanged.** They define the capsule interface and are not intended as everyday customization controls. Change capacity, layout, and structure dimensions to suit your needs. Changing the rim dimensions or fit clearances can prevent pods from sliding, being retained, or dispensing correctly. Physical fit testing is still in progress.

All dimensions are in millimeters. Images below are renders of this model; colors are illustrative.

## Choose a layout

| `layout` | Arrangement | Number of tracks |
|---|---|---:|
| `wall` | One wall-mounted array, with an optional full-width mounting header | `wall_tracks` |
| `freestanding` | Tracks on all four faces of an open support structure | `2 × (x_tracks + y_tracks)` |
| `freestanding_single_row` | One front-facing row on a tapered stand | `x_tracks` |
| `freestanding_opposing_rows` | Front and back rows on a tapered stand | `2 × x_tracks` |
| `test_track` | A short, unmounted track for checking pod fit and release | 1 track, fixed at 2 pods |

### Wall-mounted

![Three wall-mounted tracks with a continuous rounded header and two outer mounting holes](vertuo-guide-images/wall.png)

*Shown: three tracks, four pods per track; nominal capacity 12 pods.*

Pods load from the top. When enabled, wall mounts use a continuous rounded header across the full top, with exactly two holes: one at the far left and one at the far right, regardless of track count. The header is 3 mm thick in the backing plane and overlaps the track backs by 6 mm; the forward loading channels stay open. Hole centers sit above the loading mouths.

```scad
layout = "wall";
wall_tracks = 3;
pods_per_track = 4;
wall_mounts = true;
```

### Four-sided freestanding

![Six tracks arranged around an open four-sided freestanding support](vertuo-guide-images/four-sided.png)

*Shown: `x_tracks=2`, `y_tracks=1`, four pods per track; six tracks and nominal capacity 24 pods.*

`x_tracks` sets the count on **each** of the two X-running faces. `y_tracks` sets the count on **each** of the two Y-running faces. For example, `x_tracks=4` and `y_tracks=2` produces 12 tracks: four on each long side and two on each end.

```scad
layout = "freestanding";
x_tracks = 2;
y_tracks = 1;
pods_per_track = 4;
```

All freestanding structures are open at both top and bottom. They retain their support walls, legs, feet, and the small stops at the bottom of each dispensing track.

### Single front-facing row

![Three front-facing tracks on a shallow tapered stand](vertuo-guide-images/single-row.png)

*Shown: three tracks, four pods per track; nominal capacity 12 pods.*

```scad
layout = "freestanding_single_row";
x_tracks = 3;
pods_per_track = 4;
row_stand_depth = 50;
row_top_depth = 20;
```

The support tapers in depth, from a wider base to a narrower top. Tracks lean inward with the support faces. Their slot dimensions remain unchanged. `y_tracks` does not affect this layout.

### Two opposing rows

![Front and back track rows on a tapered stand, viewed from above and the side](vertuo-guide-images/opposing-rows.png)

*Shown: three tracks per face, four pods per track; six tracks and nominal capacity 24 pods. The rear row is partly hidden by the viewing angle.*

```scad
layout = "freestanding_opposing_rows";
x_tracks = 3;
pods_per_track = 4;
row_stand_depth = 50;
row_top_depth = 20;
```

Both rows lean toward the center at the top. As with the single-row layout, `x_tracks` controls the count per face and `y_tracks` is ignored.

## Everyday parameters

Edit the existing assignments near the top of the SCAD file, or use OpenSCAD's Customizer. The snippets in this guide are example settings to apply to those assignments.

| Parameter | Default | What it controls |
|---|---:|---|
| `layout` | `"wall"` | Wall, four-sided stand, single row, opposing rows, or test track |
| `pods_per_track` | 5 | Nominal capacity and length of every production track |
| `wall_tracks` | 1 | Number of tracks in the wall array |
| `x_tracks` | 1 | Tracks per X-running face; tracks per row in both row layouts |
| `y_tracks` | 1 | Tracks per Y-running face of the four-sided stand only |
| `track_spacing` | 6 | Gap between adjacent straight track bodies |
| `wall_mounts` | `true` | Adds the full-width header with two outer mounting holes in the wall layout |
| `show_capsules` | `false` | Shows illustrative capsules in preview; they are excluded from STL exports |

Nominal total pod capacity is the number of tracks multiplied by `pods_per_track`. The test track always uses two pods.

### Height follows pod count

The reusable `vertuo_track(n, mounts)` module builds a track. Its height comes from `vertuo_track_height(n)` and the `vertuo_pitch()` function.

With the current settings:

```text
Pod pitch allowance = 58 mm rim diameter + 1 mm buffer = 59 mm
Track height = 3 mm bottom stop + (pod count × 59 mm) + 12 mm feed section
```

| Pods per track | Track height |
|---:|---:|
| 2 | 133 mm |
| 3 | 192 mm |
| 4 | 251 mm |
| 5 | 310 mm |

These heights describe the track itself. Wall tabs extend above it; freestanding legs add height below it. Tapered row stands have a slightly shorter vertical projection because the complete tracks are inclined. Pods touch as they stack; the 1 mm pitch buffer is a capacity allowance, not a physical spacer between pods.

## Store Nespresso pod boxes inside the four-sided stand

![Four-sided stand surrounding an illustrative brown carton in its open center](vertuo-guide-images/box-storage.png)

*Illustration: a 160 × 110 mm outer support surrounding a generic 120 × 65 × 350 mm carton. The carton is an illustration only, not a verified Nespresso box size and not part of the printable model. It projects above the stand for access.*

The two independent structure dimensions are intended to let you size the open center around your Nespresso pod boxes. They apply **only** to `layout="freestanding"`. They do not resize the capsule tracks or change track spacing; tracks stay centered on each face, and the legs move with the structure corners.

| Parameter | Default | Meaning |
|---|---:|---|
| `freestanding_box_width` | 0 | Outside structure dimension along X; 0 uses automatic sizing |
| `freestanding_box_length` | 0 | Outside structure dimension along Y; 0 uses automatic sizing |
| `corner_margin` | 22 | Extra space at each end of an automatically sized face |
| `box_wall` | 3 | Support-wall thickness |

**Width and length are outside dimensions, not direct clear-opening dimensions.** Measure your pod boxes in the orientation you intend to store them, including any combined footprint for multiple boxes, and add room to insert and remove them.

With the default wall and track-back thicknesses, the clear opening above the legs is:

```text
Clear width  = freestanding_box_width  − 6 mm
Clear length = freestanding_box_length − 6 mm
```

If wall or track-back thickness is changed, use twice the larger of `box_wall` and `back_thickness` for a conservative allowance at the track backs.

**Account for the legs near the countertop.** Corner legs extend inward by `leg_size` (16 mm by default). A conservative centered rectangular space clear of all four legs is:

```text
Width clear of legs  = outer width  − 2 × leg_size
Length clear of legs = outer length − 2 × leg_size
```

For example, an outside footprint of **160 × 110 mm** provides a **154 × 104 mm** opening above the legs and a conservative **128 × 78 mm** rectangle between them at countertop level. A measured box footprint of 120 × 65 mm would fit inside that rectangle with additional clearance.

```scad
layout = "freestanding";
x_tracks = 1;
y_tracks = 1;
pods_per_track = 5;
freestanding_box_width = 160;
freestanding_box_length = 110;
```

There is **no internal shelf or bottom panel**: stored boxes rest on the countertop. Check their height and leave enough access to grip and remove them through the top. The tapered row layouts are not controlled by these two box-sizing settings.

### Automatic sizing and minimum sizes

Set either dimension to `0` to size that axis automatically. With the current track dimensions:

```text
Track array span = (number of tracks × 68.5 mm)
                   + ((number of tracks − 1) × track_spacing)
Automatic outside dimension = array span + 2 × corner_margin
```

A manual dimension must also accommodate the unchanged tracks and their flared mouths. The model reports an explanatory error if it is too small. At the default settings, the minimum manual dimension is 74.5 mm for a one-track face or 149 mm for a two-track face. Box-storage needs may require a larger value.

## Tapered row stands and feet

| Parameter | Default | What it controls |
|---|---:|---|
| `row_stand_depth` | 50 | Base depth of the single-row and opposing-row support |
| `row_top_depth` | 20 | Top depth of those supports |
| `row_end_margin` | 8 | Support width beyond each end of a row |
| `row_foot_outset` | 45 | Foot extension to the front and back for row layouts |
| `leg_height` | 18 | Leg height for all freestanding layouts |
| `leg_size` | 16 | Square leg cross-section |
| `foot_outset` | 12 | Left/right foot extension; also front/back extension for the four-sided stand |
| `foot_thickness` | 4 | Foot thickness |
| `foot_corner_radius` | 6 | Rounded foot corners on every freestanding layout; 0 restores square corners. Radius is capped at half the shorter foot dimension. |

Feet have flat undersides and rounded outlines, with the same overall width, length, and thickness as their rectangular counterparts.

Equal base and top depths produce vertical tracks. A narrower top produces inward lean; the same depth difference creates more lean on a shorter stand. With five pods per track and the default 50-to-20 mm taper, the lean is about 2.8°. The model rejects tapers of 20° or more. Check stability under a full pod load and during removal.

## Wall mounting details

| Parameter | Default | What it controls |
|---|---:|---|
| `mount_hole_diameter` | 4.5 | Diameter of each mounting hole |
| `mount_hole_above_top` | 10 | Hole-center height above the track mouth |
| `mount_tab_width` | 16 | Width of each outer mounting region |
| `mount_tab_height` | 22 | Header extension above the track; it also overlaps the backing by 6 mm below |
| `mount_corner_radius` | 4 | Corner radius in the wall plane; 0 restores square tabs. Capped at half the smaller overall tab dimension. |

The continuous header has rounded outer corners and a flat back. It joins both outer mounting regions across the entire track array, preserving the mounting-hole sizes and positions. The header stays in the backing plane behind the loading mouths. Choose mounting hardware appropriate to the supporting surface and check head clearance before installation.

## Loading, dispensing, and the test print

![Two-pod test track showing the flared top, side rails, and bottom release opening](vertuo-guide-images/test-track.png)

1. Face the capsule dome outward and feed its rim into the flared top opening.
2. Let the pod slide down the rails to the bottom stop or the pod below it.
3. To dispense, pull the bottom pod outward, tilt it over the stop, and lower it out of the shortened retaining lips.

The rails are intended to retain the next pod as it drops into position. This is a passive dispenser; reliable release and retention need confirmation with actual printed parts and capsules.

Use `layout="test_track"` for the fixed two-pod sample before committing to a large print. OpenSCAD geometry validation confirms a renderable solid, not physical dispensing performance.

For manufacture, render the chosen model and export it to STL, then check orientation, bridges, supports, and overall size in your slicer. Wall arrays can be considered for printing with their flat backs down. Freestanding designs are modeled upright; review the supports needed around the legs and lower walls. No external OpenSCAD libraries are required.

## Advanced settings: keep the capsule interface fixed

**Changing the pod rim dimensions is discouraged.** Once the test print is accepted, retain the validated rim dimensions and fit clearances. Adjust the number of tracks, pod count, or support dimensions instead of scaling the entire model.

For reference, the current measured capsule dimensions are **58 mm outer rim diameter, 48.5 mm inner diameter, and 2 mm rim thickness**. The configured allowances produce a **68.5 mm outside track width**, a **62.5 mm rim channel**, a **53 mm opening between the lips**, and an **11 mm rim slot**. Diameter allowances are total diametral clearances, not per-side additions.

Two rectangular relief cutouts behind the retaining lips are each 4 mm deep (`groove_cutout_depth`) and run from 4 mm above the base (`groove_cutout_start_height`) to the top of the track. The bottom stop remains 3 mm high and projects an extra 0.5 mm forward (`bottom_lip_extension`). These are the current dimensions shown in the guide renders; they still need a physical fit test. Pod pitch and track height are unchanged.

| Parameter group | Current defaults | Purpose |
|---|---|---|
| `rim_diameter`, `rim_inner_diameter`, `rim_thickness` | 58, 48.5, 2 | Measured capsule interface; preserve after validation |
| `diameter_clearance`, `inner_diameter_clearance`, `thickness_clearance` | 4.5, 4.5, 9 | Fit allowances; preserve after validation |
| `pod_pitch_buffer` | 1 | Height allowance per pod |
| `rail_wall`, `back_thickness`, `lip_thickness` | 3, 3, 2 | Track construction thicknesses |
| `bottom_stop_height` | 3 | Height of the ledge retaining the lowest pod |
| `bottom_lip_extension` | 0.5 | Extra forward projection of the lower retaining lip |
| `groove_cutout_depth`, `groove_cutout_start_height` | 4, 4 | Relief depth behind the retaining lips and its starting height above the base |
| `release_fraction` | 0.58 | Height of the lip-free bottom opening as a fraction of rim diameter, above the stop |
| `feed_height`, `feed_flare_each_side`, `feed_extra_slot_depth` | 12, 3, 1 | Loading-mouth length, outward flare, and extra slot depth |
| `capsule_body_depth` | 42 | Illustrative capsule depth in preview only; not a manufacturing dimension |

`lip_overlap` is calculated automatically from the rim and opening dimensions. Leave hidden calculations alone during normal customization. Any deliberate change to the interface or dispensing geometry should be followed by another short fit test.

---

Keep the `vertuo-guide-images` folder beside this Markdown file so its illustrations remain available when sharing the guide.

## Refresh the guide images

All six images are generated from the current SCAD source with the example settings shown above. From the repository root, run:

```powershell
.\vertuo-guide-images\render.ps1
```

The script defaults to the Windows OpenSCAD Nightly installation. For another installation, pass `-OpenSCAD 'C:\path\to\openscad.exe'`. It renders at 3300 × 2700, removes the solid background, then downsamples to transparent 1100 × 900 PNGs in `vertuo-guide-images`. Foreground colors are averaged separately from the background to keep edges clean on light and dark pages. The script uses Windows PowerShell and built-in .NET image processing (`TransparentPng.cs`); Adobe tools and Python are not required. Keep the Nature color scheme: its exact background color (`#fafafa`) is reserved for transparency and must not be used as a model color. Rendering uses temporary copies of the source with the illustrated settings. The box-storage scene adds only the generic carton described above. The original SCAD file is unchanged.
