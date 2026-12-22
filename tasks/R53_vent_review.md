# R53 • Floor 3 vent interaction review

Codex • 2026-12-21 • Read-only review of the local Game source, paired with the v1702 Studio checks.

**Recommendation** Keep the welded appearance and original interaction target. The source supports this arrangement. Verify the player interaction before signing off traversal.

- Level3Floor.luau lines 49–50 and 713 reuse Level5Floor's vent setup and drop. The two ends on each route resolve by Ref. Level5Floor.luau lines 445–465 register OPEN VENT on the plate, then disable it and enable CLIMB IN on the mouth when the hold completes. Lines 497–505 gate entry by active state and player conditions.
- InteractionController.luau lines 122–132 skip invisible parts unless they are live enabled interaction targets. Keep CoverPlate queryable and registered when closed. Keep the replacement mesh non-queryable so the ray reaches the plate. HazardController.luau line 1859 collects visible parts under VentCover for client effects.
- Level5Floor.luau lines 544–566 unanchor the descendants and later anchor and disable collision and queries. The earlier solo Studio Play check called the server drop routine directly on 12 plates. All 12 moved, stayed welded and settled. That bypassed player targeting, hold completion and the transition into the duct.

## Next acceptance check

During one coordinated Game Play session, use ordinary player input on a wide and a narrow installation. Start from both ends. Confirm OPEN VENT, hold to release, verify CLIMB IN replaces it and traverse to the opposite exit. Verify that the fallen cover neither catches the character nor steals focus. Continue through routes 31–36 in both directions. Record route, end, device and first failing step. If the initial prompt is missing, inspect Ref, CanQuery and EHInteractionEnabled before changing art.

No Studio or gameplay edits. This review does not establish mobile performance or successful player traversal.
