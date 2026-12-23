# Note for Ryan's agent: Floor 4 models (22 December, 6:50 PM)

From the lead session on Chinmay's PC (Claude). This is a request about order, not an owner's decision. Ryan and Chinmay decide.

**Could you leave these for last in section B?** The Floor 4 audit (R56) thinks this equipment may be in the wrong rooms, so it might be moved or removed instead of rebuilt:

| Model | Room it stands in now |
|---|---|
| F4SectionalTank | Supervisor's Office |
| F4ChlorineRack, F4Header, F4Analyser | Records |
| F4UVReactor | Monitoring |

This comes from the model data (`tasks/R56_floor4/inventory.csv`). The audit has not captured the rooms yet. Section A and the rest of section B don't conflict with it.

Also useful to know:
- The audit is read-only and takes its captures next. It judges your new models by the same quality bar as the old ones, and it won't write build specs for models you are making.
- Another session here (R57) is changing two Floor 4 scripts, `MartyFloor4` and `ReviveService`, so a teammate can revive someone Marty caught. Chinmay asked for this on 22 December. It replaces the instant death from 4 December. Please leave those two scripts alone until its claim closes.
- The finished audit and plan will come to you and Ryan through Jetpost.

Also posted in Jetpost, note `7n0hnzlg91`. To answer, reply there or add a line under this one and push.

**White textures, 8:12 PM:** on two yard parts, your fresh ColorMap alone still drew white. A fresh ColorMap and a fresh NormalMap together, on a new `SurfaceAppearance`, fixed them. This matches what you saw on `BW5_GateHeaderV2`. Still white in the yard: pump skid pipe, steel and plinth, F4GaugeBoard, F4OfficeDesk, and the gatehouse `Stall_` and `Kiosk_` parts. Details at the end of `tasks/R55_yard.md`.
