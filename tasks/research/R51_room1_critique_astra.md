# BlackWater — Floor 2, Room 1 art review

**Current visual grade: C+ overall. The console is approaching B. The architecture and lighting are holding the entire room back.**

The references look like somebody modelled real objects, put them in a believable building, and let the lighting reveal their imperfections. Our room looks like an exceptionally well-organised collection of procedurally generated industrial assets.

The difference is particularly obvious in the control room. We have more individual switches, gauges and mechanical components than the reference kitchen has appliances. Yet the kitchen feels considerably more real.

The biggest mistake would be spending the next week increasing polygon counts across all 190 props. Several of the most damaging problems would survive that upgrade.

I reviewed all ten supplied images and read `tasks/R51_quality_plan.md` and `tasks/Floor2_build_sheet.md`. Technical causes below are diagnoses from the visible results and documented pipeline. I have not inspected the actual meshes, UVs or material maps.

## 1. The eight biggest differences, ranked

### 1. Lighting destroys too much of the modelling

**Visual impact: Critical**

Look at reference 2, particularly the utility sink. You can distinguish the porcelain, dirt along the backsplash, individual taps, basin thickness, plumbing and wall texture. Even the dark shelving has some visible separation between its components.

Now look at our control room.

- The entire area underneath the kettle shelf disappears into a black trapezoid.
- The filing cabinet is almost invisible.
- The jacket is a silhouette.
- The underside of the console effectively disappears.
- The corridor's left-hand pipes and wall become one black mass.
- The far doorway has almost no visual information.

The reference game absolutely uses deep blacks, especially reference 4. The important difference is where it spends them. The darkness surrounds readable objects and creates uncertainty about the space beyond them.

Our darkness frequently consumes the objects themselves.

**Likely technical cause**

Excessively strong direct-to-indirect lighting ratio, insufficient local reflected light, dark base colours, and shadows from relatively small practical light sources. The warm colour cast compounds the problem by reducing separation between cream, brass, wood and dirty white.

**Exact fix**

1. Establish a neutral material test scene before adjusting the room.
2. Give each fluorescent fitting a downward-facing `SurfaceLight` spanning most of its actual illuminated area.
3. Selectively enable shadows on the fittings responsible for the main composition.
4. Add low-intensity, shadowless fill lights representing light reflected from the cream walls and floor.
5. Position those fills to reveal the cabinet, underside of the shelf, jacket folds and chair mechanism.
6. Reduce excessive ambient occlusion in the material bakes if present.
7. Keep the far doorway dark, with a faint reflection on the threshold and one visible return wall.

The control room already has multiple fittings and bounce fills according to the build sheet. Their current distribution is ineffective.

**Success criterion:** From shot 9, I should be able to identify the jacket's sleeves, the chair's adjustment mechanism and the lower cabinet doors without turning on a flashlight.

---

### 2. The texture atlases are starving the assets

**Visual impact: Critical**

Reference 1 has individually readable dirt marks around the washing machine doors, fingerprints around the controls, ageing plastic, fabric folds and woven basket detail.

Our console close-up has physically modelled switches and moving needles, but its printed identification strips look like somebody smeared petroleum jelly across them.

That immediately exposes the asset pipeline.

The console's text is especially damaging because players instinctively lean towards equipment to understand what it does.

**Technical cause**

The shared atlas arrangement documented in R51.

At an effective 1024 × 1024 resolution, assuming equal allocation and perfect packing:

| Props sharing a map | Equivalent square allocation per prop |
|---:|---:|
| 1 | 1024 × 1024 |
| 4 | 512 × 512 |
| 16 | 256 × 256 |
| 64 | 128 × 128 |
| 128 | 91 × 91 |

Actual useful resolution will be lower once padding, hidden surfaces, UV islands and uneven object shapes are considered.

A 91-pixel allocation cannot describe a detailed industrial instrument.

**Exact fix**

Reorganise texture allocation around viewing distance and surface importance.

| Asset class | Target effective density | Texture strategy |
|---|---:|---|
| Instrument faces and critical labels | 384–512+ px/stud | Dedicated printed-detail sheet |
| Hand-sized hero props | 256–384 px/stud | Dedicated or tightly grouped 1024 set |
| Console and equipment fronts | 192–256 px/stud | Dedicated front-facing set |
| Furniture and equipment sides | 96–160 px/stud | Small shared sets |
| Architectural surfaces | 64–128 px/stud | Seamless tiling materials |
| Distant repetitive hardware | 64–96 px/stud | Reusable trim sheet |

In Blender:

- Measure UV density in final Roblox studs.
- Allocate additional UV area to player-facing surfaces.
- Stack genuinely identical components, including repeated bolts and switch bodies.
- Give printed graphics independent UV allocation.
- Bake at 2048 or 4096, then inspect a downsampled 1024 version before export.
- Maintain approximately 8–16 pixels of island dilation at final resolution.
- Test every important asset under simulated lower-resolution mip levels.

For the console specifically, I would separate the casing, instrument faces, printed legends and reusable hardware into different material groups.

**Do not give all 190 props four unique 1024 maps each.** That creates a substantial texture-memory problem on phones. Reuse materials by construction type and reserve unique maps for assets whose appearance justifies them.

---

### 3. Materials have insufficient identity

**Visual impact: Very high**

Reference 3 is the strongest example.

The kettle has a rounded, glossy enamel body. Its handle reads differently. The countertop has stone veining. The cabinet doors are painted timber. The refrigerator has a different response again. Even in relatively dim light, you understand what these objects are made from.

Our control room contains:

- Painted steel
- Bakelite
- Glass
- Rubber
- Paper
- Vinyl
- Ceramic
- Chrome
- Fabric

Most currently resolve as variations of the same softly reflective coloured material.

The console, lamp, chair and mug are particularly guilty.

**Likely technical cause**

Insufficient roughness separation, uniformly distributed procedural noise, limited texture resolution and weak reflections from the lighting environment. Some materials may also have incorrect metalness treatment.

**Exact fix**

Build a calibrated library of reusable Blender materials.

These are starting values for baking, subject to visual calibration after import.

| Material | Roughness | Metalness | Required character |
|---|---:|---:|---|
| Aged cream enamel | 0.32–0.50 | 0 | Gloss remaining on protected areas |
| Exposed steel | 0.24–0.46 | 1 | Directional scratches and oxidation |
| Galvanised steel | 0.42–0.65 | 1 | Mottled zinc pattern |
| Bakelite knob | 0.22–0.40 | 0 | Polished finger contact |
| Painted desk lamp | 0.25–0.40 | 0 | Strong curved highlights |
| Vinyl upholstery | 0.38–0.65 | 0 | Fine grain and stretched creases |
| Ceramic mug | 0.16–0.30 | 0 | Broad, clean highlight |
| Meter cover | 0.08–0.20 | 0 | Restricted highlights and edge reflection |
| Cotton work jacket | 0.78–0.95 | 0 | Broad folds and subtle fibre normals |
| Old paper | 0.72–0.90 | 0 | Matte surface and edge discolouration |

Paint over metal is dielectric. Only exposed metal should receive a metallic value.

Every material needs three scales of information:

- **Large:** fading, exposure, broad discolouration.
- **Medium:** hand wear, scratches, deposits, stains.
- **Small:** grain, orange peel, brushed finish, fibres.

Bake roughness independently from colour. A greasy fingerprint should often be much more visible in the roughness map than in the colour map.

Use non-colour data for normal, roughness and metalness processing. Verify tangent-space normal orientation after FBX import using a deliberately asymmetric test surface.

---

### 4. The architecture looks assembled from repeating game modules

**Visual impact: Very high**

The landing is the worst offender.

The rectangular opening has almost perfectly sharp corners. The cream brick pattern changes abruptly above and beside it. The green wall finish ends mechanically. The ceiling feels like several large independent rectangles.

The entire room uses three dominant ingredients:

- Yellowish cream brick
- Extremely dark green brick
- Extremely dark green square floor tile

Reference 2 demonstrates how much visual information a relatively plain wall can contain. The surface is uneven, light falls across its texture, the skirting is physically distinct, and the wall colour has believable variation.

Our wall assembly looks manufactured by a level generator.

**Technical cause**

Repeated tile materials with insufficient macro variation, inconsistent texture alignment across modules, missing construction details, weak edge treatment and limited colour separation.

**Exact fix**

- Establish a continuous masonry grid across every wall segment.
- Align bed joints across the lintel and adjoining walls.
- Model proper corner returns around openings.
- Add a thin projecting ceramic or painted-steel cap above the lower wall finish.
- Introduce a curved sanitary skirting profile at floor level.
- Use separate grout colour, roughness and normal detail.
- Break repetition with a handful of large, unique wear masks.
- Add realistic doorframes, thresholds, lintels and window reveals.
- Reduce the green saturation considerably.

The detailed architectural recommendations are in section 4.

---

### 5. Too many props retain their primitive silhouettes

**Visual impact: High**

This is where the reference laundry basket, sink, kettle and toilet outperform us.

The plastic basket has an actual moulded lip, tapered sides, rounded openings and variation in cross-section. The toilet has a convincing ceramic profile with thickness, hinges and compound curvature.

Our chair looks like two rounded rectangular cushions on a mechanical stand. The desk lamp looks like a geometric shade attached to rods. The electrical cabinets look like bevelled boxes.

Bevelling a cube does not automatically make it a believable manufactured product.

**Technical cause**

The procedural generators appear to be prioritising primary dimensions and edge rounding over construction geometry, secondary forms and changing cross-sections.

**Exact fix**

For every close-range object, model the manufacturing process.

| Object | Geometry treatment |
|---|---|
| Pressed sheet steel | Folded returns, panel thickness, seams, stamped recesses |
| Cast metal | Variable radii, ribs, bosses and parting lines |
| Moulded plastic | Taper, rolled lips, varying wall thickness |
| Upholstery | Crown, compression, piping and stitched seams |
| Ceramic | Continuous curved profiles, glaze highlights and foot rings |
| Fabric | Gravity-driven folds, hems and local compression |

Recommended starting bevel ranges:

- Small stamped-metal edges: 0.004–0.012 studs.
- Equipment casings: 0.012–0.035 studs.
- Furniture edges: 0.02–0.06 studs.
- Upholstered forms: actual curved profiles with significantly larger radii.

Apply scale before bevel generation. Use two to four bevel segments where visible, controlled smoothing, weighted normals where appropriate, and explicit triangulation before the final tangent-space bake.

For rounded hero objects, use enough radial segments to eliminate visible faceting at the closest intended camera distance.

---

### 6. Objects lack convincing contact with their surroundings

**Visual impact: High**

The references have substantial contact information:

- Dirt accumulated where the washing machine sits near the floor.
- Darkening around the sink's backsplash.
- Contact between stacked towels.
- Clothes compressing against other clothes.
- Darkness inside shelving joints.
- Shadows underneath cabinet projections.

Our objects frequently appear visually detached, even where their physical coordinates might be correct.

The lamp base, chair wheels, mug, shelf contents, framed photographs and electrical cabinets all need better grounding.

**Technical cause**

Missing or insufficient local contact occlusion, limited baked resolution, strong directional shadows replacing small-scale occlusion, and possibly tiny placement gaps.

**Exact fix**

Bake two separate AO ranges in Blender:

| AO pass | Starting distance | Purpose |
|---|---:|---|
| Micro AO | 0.02–0.08 studs | Screw heads, seams, switches, joints |
| Local AO | 0.12–0.40 studs | Handles, overlapping panels, brackets |

Blend conservatively into the colour bake. Start with roughly 10–25% influence and inspect under Roblox lighting.

For static assemblies, bake surrounding geometry into the receiver where practical.

Examples:

- Darken the console surface beneath the fixed instrument bezels.
- Bake a narrow contact line behind the wall-mounted cabinets.
- Add subtle occlusion beneath the permanent shelf brackets.
- Add a thin contact shadow beneath the intercom baseplate.
- Keep movable objects independent of permanent baked shadows.

The existing PropCheck result is useful, but it reportedly covered 34 props and still found one sunk hanger. A clean transform check alone cannot establish convincing visual contact.

---

### 7. Wear looks procedural rather than caused by people

**Visual impact: High**

The reference washing machines immediately communicate age. Their grime accumulates low on the cabinet, around the doors, at edges and near components that receive frequent handling.

Our green wall tiles have noticeable scattered pale damage, yet the console that operators would touch every day remains remarkably pristine.

That reverses the expected hierarchy of wear.

**Technical cause**

Procedural noise and curvature masks are doing too much of the work. Those techniques are useful foundations, but they have no knowledge of human behaviour.

**Exact fix**

Add explicit UV-space wear masks for interaction and environmental exposure.

| Location | Appropriate wear |
|---|---|
| Console front edge | Forearm polish, chipped paint, small exposed steel spots |
| Switches | Dark finger deposits around mounting plates |
| Frequently used knob | Polished rim and faded pointer |
| Lamp | Thumb marks near switch, dust on upper shade |
| Chair | Compressed front edge, split vinyl, polished arm-height surfaces |
| Floor | Worn route between entrance and desk |
| Door | Handle-height grime and low kick marks |
| Shelf | Dust outlines, kettle rings, chipped front edge |
| Intercom | Finger-polished button and rust below fixing screws |
| Electrical cabinets | Scratches around locks and paint loss on hinges |

Keep the arrival's intentionally maintained appearance. It can be clean while displaying thirty years of use.

A particularly effective narrative detail would be an operator's regularly cleaned patch of console surrounded by increasingly neglected equipment.

---

### 8. The room lacks the irregularity of actual human occupation

**Visual impact: Medium-high**

Reference 1 has an abandoned pile of clothing, a basket on top of a machine, another basket on the floor and folded clothes leaning against each other.

Reference 3 has utensils pointing in different directions, cookware left on the stove, a note on the refrigerator and a container stored in an open cupboard.

Our room feels staged for an equipment catalogue.

The chair is presented neatly. The lamp, logbook and mug are separated and highly legible as individual assets. The notice boards have isolated rectangles of paper. The back wall has a long stretch of available space with little evidence of a worker's routine.

**Technical cause**

Placement based on clean spacing and asset visibility, without enough overlapping functional relationships or narrative asymmetry.

**Exact fix**

Create three small, believable clusters.

**The operator's desk**

- A half-completed shift entry.
- Pencil resting across the binding.
- Tea stain partially beneath the mug.
- A folded maintenance slip overlapping the logbook.
- A chair turned slightly away as though somebody stood up quickly.

**The tea shelf**

- Kettle with a cable running to a period-appropriate outlet.
- Tea tin, second mug and spoon.
- Brown splash marks on the tile behind it.
- An old ring beneath the kettle.
- A slightly sagging or repaired shelf bracket.

**The handover wall**

- Shift rota with overwritten names.
- A yellowed commissioning photograph.
- One newer maintenance instruction pinned over an older sheet.
- Empty hook beside a worn jacket.
- A handwritten note explaining an ordinary equipment problem.

Each addition should reveal something about the person who worked here. Leave deliberate empty areas around these clusters.

---

# 2. Per-prop review

### Grading standard

| Grade | Meaning |
|---|---|
| **A** | Holds up beside the supplied references at the same viewing distance |
| **B** | Close, with specific finishing work remaining |
| **C** | Clearly below reference quality |
| **D** | Requires a significant geometry, material or graphic rebuild |

Grades describe the visible result under the supplied lighting. Some assets may have better underlying geometry than these screenshots reveal.

## Arrival landing

| Prop | Grade | What is wrong | Exact fix |
|---|:---:|---|---|
| Intercom housing | B | Reasonable construction, but generic box profile and relatively uniform metal | Add folded casing returns, separate rear housing, visible gasket, hinges and edge-specific paint wear |
| Intercom speaker grille | B | Flat-looking perforation field with limited depth | Build raised outer rim, recessed speaker cavity, recessed perforation bake and dark acoustic backing |
| Red call lamp/button | C | Reads as a solid red circle | Add convex lens, chrome bezel, dark gasket and controlled luminous centre |
| Intercom identification plate | D | Appears blank or unreadable | Dedicated engraved `CONTROL` graphic with readable letter spacing and fixing screws |
| Intercom pedestal | C | Extremely simple rectangular support | Add fabricated steel seams, mounting collar, cable entry, base welds and worn lower edges |
| Intercom conduit | B | Good presence, limited connection detail | Add compression glands, correctly seated clips and a visible termination into the housing |
| Intercom baseplate | C | Very bright flat plate, somewhat disconnected from the floor | Add anchor nuts, washers, rounded plate corners, bolt rust and floor-contact grime |
| Wooden bench | C | Thin straight slats and basic black frame, little perceived weight | Give slats substantial profiles, end grain, carriage bolts, welded steel frame and worn sitting surfaces |
| Commissioning plaque | B | Strong period idea, lettering is too soft to reward examination | Dedicated high-resolution inscription, raised border, cast-metal patina and individually modelled corner fixings |
| Cork notice board | C | Flat brown rectangle with a thin frame | Add recessed cork, substantial frame profile, backing shadow, worn corners and pinholes |
| Pinned notices | D | Currently resemble coloured paper placeholders | Author actual printed sheets, curled corners, fasteners, faded ink and overlapping pages |
| Left-side warning sign | C | Cropped in capture, visible portion looks extremely clean and white | Inspect full sign, add enamel edging, sensible typography, fixings and slight ageing |
| Landing fluorescent fittings | C | Ceiling illumination has little visible fixture character from this angle | Add pressed reflectors, tube end fittings and believable mounting shadows |
| Pale floor scrap or marking at left | C | Ambiguous triangular shape that could be a paper, texture or intersection | Confirm identity and grounding, then give it a readable silhouette and contact shadow |

## Corridor

| Prop | Grade | What is wrong | Exact fix |
|---|:---:|---|---|
| Large blue pipeline | B | Strong industrial scale, but substantial sections disappear into black | Add controlled side illumination, enamel roughness breakup, weld seams and local corrosion |
| Yellow pipeline | B | Good visual differentiation, excessive colour consistency | Desaturate slightly, add chipped clamps and joint-specific grime |
| Grey pipeline | B | Best-lit pipe, still relatively uniform along its length | Introduce galvanised variation, joint discolouration and connection details |
| Pipe flanges | B | Recognisable shapes, some edges look quite hard | Add gasket separation, chamfered bolt holes, washers and bolt-specific ageing |
| Pipe bolts and nuts | B | Useful silhouette detail, difficult to distinguish material | Reuse a sharp hardware texture sheet with threaded ends and worn zinc |
| Pipe hanger rods | C | Very thin rods become visually disconnected from the structure | Add threaded ends, nuts, clamps and substantial ceiling anchors |
| Pipe supports and clamps | C | Support construction is difficult to read | Give each support a visible saddle, load-bearing bracket and real attachment to the ceiling |
| Pipe identification bands | C | White bands catch attention while lettering remains indistinct | Independent printed strip with service name, direction arrow and faded edges |
| Pipe wall penetrations | C | End connections are indistinct against the wall | Model proper sleeves, escutcheons, grout rings and local water deposits |
| Corridor fluorescent housings | C | Repeated clean rectangular troughs with limited construction detail | Add folded reflector wings, ballast casing, sockets, clips and hardware |
| Fluorescent tubes | B | Read correctly, although overly uniform from fitting to fitting | Give tubes subtle end darkening, modest colour variation and realistic brightness |
| Three framed photographs | C | Black rectangles containing images that disappear in shadow | Improve image density, use period photography, introduce glass response and light one photograph deliberately |
| Photograph frames | C | Heavy, simple dark borders | Use profiled wood or metal frames, stepped backing, mitred corners and edge wear |
| Observation window frame | C | Extremely heavy black rectangular sections | Add separate glazing beads, slim steel mullions, putty or rubber seals and painted reveals |
| Wired observation glass | B | Wire pattern is promising, but glass depth and reflection remain weak | Give the glass a subtle tint, restrained reflection, slight grime and a credible internal wire scale |
| Control-room door | C | Dark slab with very little readable construction | Build a pressed-steel leaf with proper perimeter seams, hinges, latch, kick plate and door stop |
| Control-room door signage | C | Bright rectangular patch with limited character | Use a period enamel sign, raised rim, small screw heads and clear lettering |
| Far corridor signage | C | Unreadable from the approach, sitting above a featureless void | Improve lettering density and allow light to fall across the sign and upper doorframe |
| Dark round fitting above far doorway | C | Its purpose is difficult to identify | Clarify the silhouette, mounting and functional detail, then catch one edge with light |
| Far doorway assembly | D | Reads as a black rectangle cut into a wall | Model frame depth, visible threshold, side return, gasket and a glimpse of adjoining architecture |

## Control room — furniture and personal objects

| Prop | Grade | What is wrong | Exact fix |
|---|:---:|---|---|
| Operator chair, overall | C | The proportions and construction feel simplified and geometric | Rebuild around a specific period industrial swivel chair reference |
| Chair seat | D | Rounded rectangular slab with minimal upholstery behaviour | Sculpt crown, compressed front edge, piping, wrinkles, vinyl grain and exposed underside |
| Chair backrest | D | Appears like a second bevelled cushion block | Give it compound curvature, thinner sides, rear backing plate and visible attachment hardware |
| Chair support | C | Flat-looking upright with little mechanical separation | Add formed steel bracket, adjustment holes, bolts and a tension mechanism |
| Chair pedestal | B | Functional shape, missing surface definition | Separate steel tube, collar, adjustment lever and worn bearing housing |
| Chair legs and castors | C | Thin, partially disappearing components | Add substantial cast leg profiles, wheel forks, axles and rubber tyre contact |
| Desk lamp shade | C | Basic cone or bell silhouette, almost no material personality | Create a spun-metal profile with rolled lip, enamel interior, top vents and bulb socket |
| Desk lamp arms | B | Good inclusion of mechanical detail, still visibly rod-based | Add hinge plates, pivot screws, spring hooks and painted steel sections |
| Desk lamp springs | B | One of the better small details | Improve metal response and anchor each end convincingly |
| Desk lamp base | C | Simple shallow disc | Add a stepped cast weight, rubber foot, switch, cable opening and circular desk grime |
| Desk lamp cable | D | No convincing cable route is visible | Route a flexible cable naturally to a socket or rear console entry |
| Operator mug | C | Extremely clean white cylindrical form | Add actual ceramic profile, foot ring, lip thickness, curved handle, tea residue and a chipped rim |
| Open shift logbook | C | Pages appear blank or washed out, edges are rigid | Add curved page stacks, binding, ruled lines, handwritten entries and worn page corners |
| Pencil or pen | C | Thin straight dark object, weak material definition | Model sharpened tip or pen cap, worn paint and a small contact shadow |
| Wall telephone | C | Recognisable but loses detail because of scale and shadow | Dedicated Bakelite body, clearly separated handset, rotary dial details and a properly draped cord |
| Tea shelf | C | Thin shelf with an implausibly dominant black shadow | Add substantial edge profile, triangular brackets, fixings and restrained local AO |
| Kettle | C | Recognisable at distance, lacks the visual richness of reference 3 | Turn a compound curved body profile, separate spout, lid, rolled rim, handle mounts and heat staining |
| Shelf mug or cup | C | Reads as a tiny pale cylinder | Give it ceramic thickness, handle, contents or interior staining |
| Rectangular tea tin or box | C | Looks like a solid coloured brick | Add rolled lid, seams, faded printed graphics and minor dents |
| Small shelf containers | C | Difficult to identify individually | Give each a distinct lid, functional scale and recognisable surface graphics |
| Filing cabinet | C | Most of its shape disappears into the room's darkness | Reveal it with fill, then add stamped drawer fronts, label pulls, side reveals and chipped edges |
| Wall electrical cabinets | C | Two conspicuously similar rectangular boxes | Add pressed doors, hinges, latches, folded flanges, panel labels and different maintenance histories |
| Electrical cabinet latches | C | Tiny components with minimal visual hierarchy | Add shaped quarter-turn handles, escutcheons, scratches and real recesses |
| Overhead electrical trunking | C | Plain cream rectangular bar | Add cover seams, end caps, couplings, screws and wall brackets |
| Vertical electrical conduit | C | Simple straight connections | Add bends, glands, retaining clips and alignment with cabinet entries |
| Small wall clipboard | C | Appears as an indistinct rectangular patch | Add shaped board, bright spring clip, layered sheet and handwritten inspection marks |
| Black-framed wall sheet or board | C | Flat graphic within a chunky rectangular border | Introduce a proper frame profile and readable document hierarchy |
| Coat hooks | C | Small dark shapes merging together | Model curved hooks, mounting base and bright worn tips |
| Hard hat | D | From this distance it reads closer to an oval shell than a safety helmet | Rebuild crown, brim, reinforcing ribs, inner suspension, hanging orientation and impact scuffs |
| Hanging work jacket | D | Almost entirely black, with an ambiguous silhouette | Build gravity-driven cloth folds, separate sleeves, collar, pocket flaps, cuffs and hem, then give it side fill |
| Control-room window interior trim | C | Visually heavy and almost black | Use painted steel sections with visible glazing detail and worn lower sill |

## Control console and instrumentation

This is the strongest asset group in the room. Preserve the basic design.

| Prop | Grade | What is wrong | Exact fix |
|---|:---:|---|---|
| Main console silhouette | B | Convincing period industrial form, although still quite monolithic | Add structural separation between pedestal, desk, instrument deck and rear housing |
| Cream enamel instrument deck | B | Good broad curves, visually too clean and uniform | Add orange-peel normal, forearm polish, panel seams, mounting screws and asymmetric wear |
| Console desk ledge | C | Large uninterrupted neutral surface with weak material response | Add realistic laminate or enamel finish, edge trim, scratches and object-specific contact detail |
| Console lower cabinet | C | Largely lost in black | Add access panels, recessed plinth, ventilation, handles and local reflected light |
| Console end cheeks | B | Shape is mostly successful, edges still feel mathematically uniform | Add folded metal returns and fastener detail with varied wear |
| Analogue meter housings | B | Good repetition and form, slightly shallow and simplistic | Create separate bezel, recessed meter body, gasket and individually shaded corner screws |
| Meter faces | C | Tiny markings are soft, centres look washed out | Dedicated instrument-face sheet with accurate ticks, numerals, units and manufacturer markings |
| Meter needles | B | Useful variation and believable presence | Add pivot caps, tapered profiles, subtle separation shadows and accurate alignment |
| Meter covers | C | Very little evidence of a separate transparent protective surface | Introduce restrained cover highlights and a recessed border, avoiding expensive layered transparency |
| Indicator lamp assemblies | B | Clear colour coding and recognisable bezels | Add domed translucent-looking lenses, separate gasket rings and subtle interior reflectors |
| Toggle switch levers | B | Good physical variation, though some look thin and mechanically incomplete | Add tapered shafts, threaded collars, retaining nuts and rubber boots where appropriate |
| Toggle switch mounting plates | C | Repeated small pale rectangles with insufficient construction detail | Add stamped recesses, screw heads and local grime |
| Large black selector knobs | C | Flat dark discs with a white marker | Add fluted grip, stepped profile, brass retaining screw and pressure-polished rim |
| Upper printed identification strip | D | Completely fails at close inspection | Rebuild with dedicated high-resolution engraved or printed legends |
| Lower printed identification strip | D | Same problem, especially damaging at interaction distance | Allocate separate graphic space and use high-contrast period typography |
| Wall mimic diagram | C | Communicates the system concept but looks like a flat dark sign | Add an enamel backing board, physical trim, mounting hardware and higher-resolution graphics |
| Mimic diagram lamps | B | Useful mechanical references, insufficient separation from the graphic | Add raised bezels and independently controlled luminous centres |
| Mimic diagram pipe lines and legends | C | Lines are clean but visually synthetic, lettering lacks authority | Match the thickness, colour conventions and typography across all plant instrumentation |

### Overall prop assessment

I would award **no unconditional A grades from these captures**.

The main console silhouette, pipe flanges, indicator assemblies, intercom housing and some mechanical details are within reach. The biggest rebuilds are the chair, jacket, hard hat, printed graphics and door assemblies.

The fire point and extinguisher specified in the arrival brief are not identifiable in these five views. I cannot grade them from the supplied evidence.

---

# 3. Lighting review

## What the references are doing better

| Characteristic | References | BlackWater |
|---|---|---|
| Key light | Reveals the shape of an object | Frequently illuminates the centre of a surface |
| Fill | Retains material information in shadow | Several shadow areas become solid black |
| Falloff | Gradual transition into darkness | Abrupt transitions around shelving and wall edges |
| Colour | Relatively neutral with local temperature differences | Strong yellow-green cast across the room |
| Highlights | Distinguish porcelain, metal, paint and plastic | Many materials have similar muted highlights |
| Contact shadows | Tight around individual components | Large projected shadows dominate |
| Exposure | Preserves a useful range of middle values | Bright cream areas compete with crushed blacks |
| Direction | Gives surfaces dimensionality | Frequently top-down and symmetrical |

Reference 4 is particularly important. It has extremely dark areas, but the lit paint buckets, roller, cardboard box and masonry retain their identity.

That is the horror lighting principle I would adopt here. **Control what the player can see, and give the visible objects enough information to be convincing.**

## Proposed lighting arrangement

### Arrival landing

The landing should feel unnervingly maintained.

- Use a slightly cool-neutral fluorescent key, approximately 4000–4300 K in visual appearance.
- Give the intercom a controlled side highlight.
- Let the commissioning plaque catch a grazing reflection across its lettering.
- Introduce a broad, weak bounce from the opposite cream wall.
- Reduce the bright symmetrical patches on either side of the opening.
- Keep the corridor progressively darker beyond the landing.

The intercom should attract attention before the notice board or floor does.

### Corridor

The current corridor is compositionally useful. The long perspective, pipe runs and observation window are worth keeping.

Its repetitive lighting needs breaking up.

I would organise it into three overlapping pools:

1. **Entrance pool** revealing the first pipe flange and photograph.
2. **Observation-window pool** revealing the occupied-looking control room beyond the glass.
3. **Threshold pool** revealing the destination sign, frame and a small amount of the next space.

Between those pools, progressively reduce the fill.

Keep one fitting subtly weaker or colder. Resist the temptation to make half the corridor flicker.

At the far end, a thin reflection across the floor or a visible side wall would make the darkness feel spatially deep. The current black rectangle reads as an unfinished area.

### Control room

This room needs the largest lighting redesign.

The desk lamp is an excellent opportunity to introduce a second, warmer practical source. Currently it contributes little to the composition.

I would use:

| Source | Visual colour | Function |
|---|---|---|
| Main overhead fluorescent | 4000–4300 K | Primary room illumination |
| Secondary fluorescent | 3900–4100 K | Reveal rear wall and electrical cabinets |
| Desk lamp | 2800–3100 K | Warm pool over the logbook and frequently used switches |
| Window spill | 4300–4800 K | Subtle separation along the chair and jacket |
| Wall bounce | Neutral, slightly warm | Recover information below shelf and console |

These are artistic colour-temperature targets to approximate through Roblox light colours.

The desk lamp should illuminate the actual things an operator would need to read. Let the logbook and nearby switches benefit from that pool. Give the shade a highlight and the back of the chair a slight rim.

The kettle shelf needs a small amount of light arriving from the room-facing side. The current shadow is much too dominant.

## Practical Roblox starting settings

These are tuning values for a first pass. Exact brightness depends on room dimensions, global exposure and the imported materials.

| Light type | Brightness | Range | Shadows |
|---|---:|---:|---|
| Primary fluorescent `SurfaceLight` | 0.8–1.6 | 12–18 studs | Selected fixtures |
| Secondary fluorescent | 0.4–0.9 | 10–15 studs | Usually off |
| Desk lamp `SpotLight` | 0.6–1.2 | 5–8 studs | High tier only, if useful |
| Cream-wall bounce | 0.10–0.30 | 7–12 studs | Off |
| Local shelf/cabinet fill | 0.08–0.20 | 5–8 studs | Off |
| Small indicator glow | 0.05–0.15 | 1–2 studs | Off, only if necessary |

Keep `GlobalShadows` enabled and begin with relatively soft shadows. Use restrained bloom on genuinely bright sources. Disable depth of field and decorative post-processing while calibrating the room.

Avoid solving the darkness by increasing global exposure substantially. That will wash out the meter faces before it fixes the jacket.

### A useful exposure test

Temporarily capture the room in greyscale.

Check whether you can distinguish:

- Chair from floor.
- Jacket from wall.
- Electrical cabinet doors from their frames.
- Lamp shade from the console.
- Individual pipes from the ceiling.
- Far doorway from the space beyond it.

As a starting photographic target, retain some shadow detail around RGB-equivalent values of 20–45 on readable dark objects, with occupied midtones significantly above that. Reserve near-black for genuine cavities and deliberate horror silhouettes.

This is a screenshot review target, not a prescribed material colour.

## Phone performance

I would begin with a conservative budget and increase it only after measuring on actual target devices.

| Feature | Higher-end desktop | Mid-range phone | Low-end phone |
|---|---:|---:|---:|
| Visible local shadow-casting lights | 3–4 | 1–2 | 0–1 |
| Shadowless local illumination | 6–10 | 4–6 | 2–4 |
| Desk lamp dynamic shadow | Optional | Off | Off |
| Indicator lights | Mostly material-driven | Material-driven | Material-driven |
| Contact detail | Baked plus dynamic | Baked | Baked |
| Bloom | Restrained | Minimal | Off if necessary |
| Depth of field | Off during gameplay | Off | Off |
| Decorative flicker updates | Limited | Reduced | Minimal |

These are initial budgets, not measured guarantees.

Additional rules:

- Never put an individual dynamic light behind every console indicator.
- Let the coloured lens material carry most of the effect.
- Keep light ranges tightly bounded so lights do not unnecessarily overlap adjacent rooms.
- Disable expensive lights beyond the relevant room or sightline, while preserving the view through the observation window.
- Use baked contact information so the low-quality lighting tier still looks grounded.
- Reuse fixture geometry and material maps.
- Prefer opaque geometry over multiple layers of transparent glass.
- Measure frame time with the flashlight active and four avatars present.

A low-end phone should retain the same composition, directional guidance and readable equipment even when expensive shadows are reduced.

---

# 4. Architecture surfaces

This is the area I would rebuild before approving another room.

## 4.1 Cream upper walls

**Current grade: C**

The existing masonry is too regular, too yellow and too strongly outlined by dark grout. It resembles a repeating brick material applied to rectangular wall pieces.

The most obvious defect is above the landing opening, where the pattern appears to change alignment across wall sections.

### Exact fix

Create a coordinated glazed-brick or sanitary-tile material.

- Use a consistent physical module across the entire environment.
- Preserve uninterrupted horizontal courses.
- Introduce realistic cut pieces at corners and openings.
- Give the glazed faces a shallow rolled edge through the normal map.
- Recess the grout visually.
- Vary tile roughness subtly.
- Allow a small amount of broad colour variation between kiln batches.
- Make grout lighter and less uniformly black.
- Add a few isolated repaired or replaced tiles.
- Introduce condensation or deposit marks only where the building would produce them.

Starting base-colour swatches for material testing:

| Surface | Starting sRGB colour |
|---|---|
| Aged ivory tile | `#C7C3AD` |
| Slightly cooler replacement tile | `#BDBFB1` |
| Aged cement grout | `#888675` |
| Dark accumulated joint grime | `#59584E` |

Inspect these under neutral lighting before applying the room grade.

For the landing, I would seriously consider returning closer to the original arrival brief's cream gloss painted surface. The present extensive brick treatment makes the room resemble a tiled service basement. A transition from clean painted plaster in the arrival to glazed masonry deeper in the plant would give the floor more architectural progression.

## 4.2 Green lower walls

**Current grade: C−**

The green is too dark and too saturated. It repeatedly collapses into black, with isolated pale damage marks appearing over it.

The result resembles a dark texture with procedural speckles.

### Exact fix

Use a muted, institutional bottle green.

Suggested starting colours:

| Surface | Starting sRGB colour |
|---|---|
| Main green enamel | `#466052` |
| Older faded enamel | `#53695C` |
| Dark protected areas | `#34483F` |
| Exposed grey primer | `#81867C` |

The current material reportedly already received a 1.5× colour lift. I would inspect the source albedo and lighting independently before applying another multiplier.

Add:

- A distinct rounded divider tile or enamel cap.
- A slightly polished band at hand height.
- Local trolley scuffs near corners.
- Limited vertical water marks below joints.
- Small chips revealing primer before bare metal or masonry.
- A few darker repairs.

Reduce broad random pale speckling by roughly two-thirds as a first experiment.

The wall should look like an old surface that was regularly wiped down.

## 4.3 Floor

**Current grade: C**

The floor is one of the most damaging elements in the room because it occupies a substantial portion of every screenshot.

The green squares are extremely dark, the brown accent tiles appear sporadic, and the central glossy area looks like a repeated reflective material.

Reference 1 has floor tiles with identifiable relief, changes in value, subtle dirt in joints and a clear sense of scale.

### Exact fix

Build a dedicated seamless floor material containing a larger assortment of individual tiles.

- Use a 1024 tile covering approximately 6–8 studs as a starting point.
- Preserve consistent physical tile dimensions across all rooms.
- Include several tile variants inside the repeat.
- Introduce shallow rounded tile edges.
- Recess joints through the normal map.
- Give the grout a different roughness response.
- Reduce the green's saturation.
- Remove arbitrary accent tiles unless they form an intentional institutional pattern.

Then apply a separate, large-scale traffic-wear treatment.

The worn route should visibly connect:

**Lift → intercom → corridor → control-room door → operator's chair.**

That wear should include:

- Slightly lighter tile centres.
- Lower roughness along regularly travelled paths.
- Darker edges near walls.
- Local rubber heel marks.
- Short curved castor marks under the chair.
- Occasional isolated chips.
- Dust accumulation behind permanent furniture.

A worn walking line should emerge naturally from the floor material. Avoid painting an obvious bright stripe through the middle of the room.

## 4.4 Ceiling

**Current grade: C−**

The ceiling looks like large, flat panels placed above the environment. The landing has conspicuous seams. The control-room ceiling has very uniform dark corners and isolated thin lines.

There is very little evidence of how the building is constructed.

### Exact fix

Choose one clear ceiling construction system.

For this period and setting, I would use painted reinforced concrete with shallow slab joints and exposed electrical conduit.

Add:

- Fine painted-concrete grain.
- Broad, restrained discolouration.
- Consistent construction joints.
- Small mounting plates beneath hangers.
- Conduit feeding fluorescent fixtures.
- Junction boxes at changes in direction.
- Occasional repairs around old fixing points.
- Very subtle moisture staining near penetrations.

Keep the previous removal of conspicuous procedural rings and patches. The ceiling should remain visually quiet.

The fluorescent fittings and pipe supports should create most of the overhead detail.

There are also thin bright white lines visible in several captures, especially around the upper corners of the control room and above the console. Investigate whether these are Studio overlays, mesh seams, light leaks or texture artefacts. They should be absent from final gameplay.

## 4.5 Skirting and wall-to-floor transition

**Current grade: C**

The current light-coloured strips run very uniformly around the room and occasionally look detached from the rest of the architecture.

### Exact fix

Use a sanitary cove profile appropriate to an industrial wet building.

A reasonable starting cross-section:

- Height of approximately 0.30–0.50 studs.
- Projection of approximately 0.06–0.12 studs.
- Rounded concave transition into the floor.
- Small rolled or chamfered top edge.
- Matching internal and external corner pieces.

Use a continuous trim-sheet material with accumulated grime concentrated in the protected lower edge.

Model the visible profile and keep the walking collider flat. Players should never feel a small collision bump when walking next to a wall.

## 4.6 Doors and openings

**Current grade: D for the landing opening, C for the control-room door**

The landing entrance is a major architectural problem because it is the central feature of the first shot.

At present, it reads as a perfectly rectangular hole in a tiled wall.

The far doorway suffers from the same problem, compounded by darkness.

### Exact fix

Build an actual opening kit consisting of:

1. Structural lintel.
2. Tiled or painted inner reveals.
3. Pressed-steel jamb profile.
4. Separate door stop.
5. Seal strip.
6. Threshold plate.
7. Fixing screws or anchors.
8. Corner protection where appropriate.

For the control-room door, add:

- Proper leaf thickness.
- Three visible hinges.
- Lever handle with a backplate.
- Latch.
- Bottom kick plate.
- Door closer or visible mounting marks.
- Worn paint on the leading edge.
- A realistic floor stop.

Maintain the required eight-stud clear width where the crew travels together. Keep decorative geometry non-colliding where it might snag a player.

The wall tile courses must continue logically around the opening. The lintel should look like it carries the wall above it.

## 4.7 Observation window

**Current grade: B−**

This is one of the more promising architectural features.

It creates a clear relationship between the corridor and the control room. That relationship is valuable for environmental storytelling and horror pacing.

The issue is the heavy black framing.

### Exact fix

- Narrow the visually dominant frame members.
- Construct a stepped steel section.
- Recess the glass into a distinct glazing channel.
- Model the sill with a slight projecting lip.
- Add visible putty or rubber seals.
- Give the lower sill a worn upper edge.
- Add a few dried cleaning streaks.
- Keep wire reinforcement subtle at normal viewing distance.

Allow the desk lamp to be visible through this window before players enter the room. That warm pool would make the control room feel occupied even when empty.

---

# 5. Shot-by-shot verdict

| Our shot | Grade | Strongest element | Biggest failure | First change |
|---|:---:|---|---|---|
| **6 — Landing** | C | Intercom and commissioning plaque establish the period | Sharp rectangular opening, repetitive masonry and dark green surfaces | Rebuild the opening and recalibrate wall materials |
| **7 — Corridor** | B− | Pipe runs, strong perspective and observation window | Crushed left wall, repetitive lighting and black destination | Introduce three controlled lighting pools |
| **8 — Control room** | C+ | Console and desk-lamp composition | Black shelf shadow, simplified chair and missing material separation | Relight the shelf and rebuild the chair |
| **9 — Control room looking back** | C | Electrical equipment and personal belongings suggest a worker | Indistinct jacket, empty wall areas, primitive equipment casings | Rebuild personal belongings and improve side illumination |
| **10 — Console close-up** | B− | Mechanical organisation, gauges and switches | Unreadable legends, weak material differentiation and insufficient use wear | Dedicated printed-detail atlas and separate material response |

---

# 6. Recommended R51 production order

I would change the order of the quality plan slightly. Increasing the prop quality before establishing the material and lighting standard risks repeatedly rebaking assets.

| Priority | Work | Approval condition |
|---:|---|---|
| 1 | Neutral material test environment | Enamel, steel, ceramic, vinyl, paper and fabric are distinguishable |
| 2 | Room lighting calibration | Shadowed props remain identifiable in all five views |
| 3 | Console texture and graphic rebuild | Switch legends and instrument units are legible at interaction distance |
| 4 | Wall, floor and architectural trim rebuild | No conspicuous material repetition or primitive openings |
| 5 | Chair, lamp and operator desk | Holds up beside reference 3 at equal screen size |
| 6 | Telephone, kettle, mug and shelf | Each object has a distinct manufactured construction and material |
| 7 | Jacket, helmet and handover wall | Personal belongings read clearly as worn human possessions |
| 8 | Intercom, bench, plaque and notice board | Landing establishes the 1962 plant immediately |
| 9 | Pipes, fixtures and secondary hardware | Every connection, support and termination makes physical sense |
| 10 | Contact, placement and device verification | No visible floating, sinking, intersections or major mobile regressions |

## What I would insist on before approving Room 1

- Every readable label remains sharp at its intended viewing distance.
- The chair looks upholstered.
- The kettle and mug visibly have different material responses.
- The desk lamp genuinely illuminates the working area.
- The jacket has recognisable folds and a convincing hanging silhouette.
- The landing opening has physical architectural construction.
- The green wall and floor remain distinguishable in shadow.
- The corridor ends in a believable dark space.
- The wall tiles remain aligned across architectural sections.
- Every object appears physically supported.
- The low-end lighting tier preserves all important visual information.
- The room still feels deliberately clean, maintained and quietly wrong.

### What cannot be verified from these screenshots

I cannot establish actual UV density, imported texture resolution, normal-map orientation, bevel dimensions, exact physical contacts, hidden intersections, collision behaviour, motion, sound or mobile frame time. The captures also do not include close inspections of the intercom, telephone, shelf, helmet, jacket or fire point.

Those require asset inspection and additional in-play captures before final approval.

---

**Final verdict:** Room 1 has a sound layout, a coherent identity and several genuinely promising equipment designs. It is still visibly below the reference bar.

The most important improvement is to make the building and its contents look like they have shared the same thirty years of history. Right now, the room's individual assets look recently manufactured, the tiles look procedurally aged, and the lighting hides the relationship between them.

Fix that relationship first. Then the additional geometry and texture resolution will be worth the expense.