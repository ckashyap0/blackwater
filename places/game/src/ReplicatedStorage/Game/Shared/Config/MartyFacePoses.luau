-- (Nov 24 d) GENERATED in Blender (Assets/Blender/BW_MartyFACS_v2.blend: the face rig's FACS frames mixed into Marty's
-- faces; marty_face_poses.json). Each pose: bone = {qx,qy,qz,qw, x,y,z}, its change in MartyR15 armature space (metres)
-- - the same format as Config.MartyScreamPose. MartyRig.FaceMix blends them; MartyDeathCut plays the Blender timeline
-- (stare -> smirk -> snarl -> breath -> SCREAM -> trembling hold). scream = the reference: jaw wide, both fang rows
-- bared, lips peeled back, brows crushed down and in, nose wrinkled, eyes wide.
-- (R48) REALISM: false drops the hand-derived blink pose below, leaving the Blender export exactly as it was.
local REALISM = true
local P = {
	stare={
		LowerLipL={0,0,0,1,0,0,0.0008},
		LowerLipR={0,0,0,1,0,0,0.0008},
		UpperLipL={0,0,0,1,0,0,-0.0008},
		UpperLipR={0,0,0,1,0,0,-0.0008},
		LidUpperL={-0.06976,0,0,0.99756,0,-0.27264,-0.0019},
		BrowInnerL={0,0,0,1,-0.0014,-0.0007,-0.00385},
		BrowOuterL={0,0,0,1,0,0,-0.0014},
		LidUpperR={-0.06976,0,0,0.99756,0,-0.27264,-0.0019},
		BrowInnerR={0,0,0,1,0.0014,-0.0007,-0.00385},
		BrowOuterR={0,0,0,1,0,0,-0.0014},
	},
	smirk={
		Jaw={0,0,-0.01396,0.9999,-0.0005,-0.00003,0},
		LowerTeeth={0,0,-0.01396,0.9999,-0.0005,-0.00003,0},
		LowerLipL={0,0,-0.01396,0.9999,-0.0005,-0.00003,0},
		LowerLipR={0,0,-0.01396,0.9999,-0.0005,-0.00003,0},
		UpperLipR={0,0.18224,0,0.98325,-0.68473,0.002,0.12487},
		BrowInnerL={0,0,0,1,-0.0052,-0.002,-0.0082},
		BrowOuterL={0,0,0,1,0,0,-0.0024},
		LidUpperR={0.04397,0,0,0.99903,0,0.1706,0.02071},
		LidLowerR={-0.05373,0,0,0.99856,0,-0.20995,-0.00484},
		NoseR={0,0,0,1,0,0,0.00075},
		BrowInnerR={0,0,0,1,0.0028,-0.0008,-0.0016},
	},
	-- (Nov 25 b, Ryan's side-profile reference) the jaw now hinges by the ear (Blender HINGE 0,-0.015,1.872), so the chin
	-- drops DOWN and the mouth opens forward instead of folding back into his neck; full lips; fangs slide out further
	snarl={
		Jaw={0.04362,0,0,0.99905,0,0.1621,0.00843},
		LowerTeeth={0.04362,0,0,0.99905,0,0.1541,0.01443},
		LowerLipL={0.04362,0,0,0.99905,0.001,0.1591,0.00543},
		LowerLipR={0.04362,0,0,0.99905,-0.001,0.1591,0.00543},
		LipCornerL={0,0,0,1,0.003,0.001,0},
		LipCornerR={0,0,0,1,-0.003,0.001,0},
		UpperTeeth={0,0,0,1,0,-0.01,-0.009},
		UpperLipL={0,0,0,1,0.002,-0.004,0.008},
		UpperLipR={0,0,0,1,-0.002,-0.004,0.008},
		NoseL={0,0,0,1,0,-0.001,0.005},
		BrowInnerL={0,0,0,1,-0.007,-0.003,-0.011},
		BrowOuterL={0,0,0,1,0,0,-0.002},
		CheekL={0,0,0,1,0,-0.001,0.004},
		NoseR={0,0,0,1,0,-0.001,0.005},
		BrowInnerR={0,0,0,1,0.007,-0.003,-0.011},
		BrowOuterR={0,0,0,1,0,0,-0.002},
		CheekR={0,0,0,1,0,-0.001,0.004},
	},
	scream={
		Jaw={0.19081,0,0,0.98163,0,0.69517,0.13993},
		LowerTeeth={0.19081,0,0,0.98163,0,0.67917,0.15693},
		LowerLipL={0.19081,0,0,0.98163,0.001,0.68717,0.12993},
		LowerLipR={0.19081,0,0,0.98163,-0.001,0.68717,0.12993},
		LipCornerL={0,0,0,1,0.004,0.001,-0.002},
		LipCornerR={0,0,0,1,-0.004,0.001,-0.002},
		UpperTeeth={0,0,0,1,0,-0.016,-0.017},
		UpperLipL={0,0,0,1,0.002,-0.007,0.013},
		UpperLipR={0,0,0,1,-0.002,-0.007,0.013},
		LidUpperL={-0.04362,0,0,0.99905,0,-0.1704,-0.00565},
		LidLowerL={-0.02618,0,0,0.99966,0,-0.10218,-0.00518},
		NoseL={0,0,0,1,0,-0.001,0.004},
		BrowInnerL={0,0,0,1,-0.008,-0.004,-0.014},
		BrowOuterL={0,0,0,1,0,0,-0.002},
		CheekL={0,0,0,1,0,-0.002,0.005},
		LidUpperR={-0.04362,0,0,0.99905,0,-0.1704,-0.00565},
		LidLowerR={-0.02618,0,0,0.99966,0,-0.10218,-0.00518},
		NoseR={0,0,0,1,0,-0.001,0.004},
		BrowInnerR={0,0,0,1,0.008,-0.004,-0.014},
		BrowOuterR={0,0,0,1,0,0,-0.002},
		CheekR={0,0,0,1,0,-0.002,0.005},
	},
	jaw={
		Jaw={0.19081,0,0,0.98163,0,0.69617,0.13993},
		LowerTeeth={0.19081,0,0,0.98163,0,0.69617,0.13993},
		LowerLipL={0.19081,0,0,0.98163,0,0.69617,0.13993},
		LowerLipR={0.19081,0,0,0.98163,0,0.69617,0.13993},
	},
	funnel={
		LowerLipL={0,0,0,1,-0.003,-0.006,0.002},
		LowerLipR={0,0,0,1,0.003,-0.006,0.002},
		LipCornerL={0,0,0,1,-0.008,-0.004,0},
		LipCornerR={0,0,0,1,0.008,-0.004,0},
		UpperLipL={0,0,0,1,-0.003,-0.006,-0.001},
		UpperLipR={0,0,0,1,0.003,-0.006,-0.001},
	},
	-- (Dec 22 m, hand-derived from the poses above, for Utilities.MartyCatch) grin: a smile held too wide and too still, one
	-- corner higher, the lower lids pushed up under eyes that stay open. roar: the scream with the jaw let down to 33 degrees
	-- about the same hinge (solved from the 'jaw' pose: y -0.0119, z 1.8607), the corners pulled down with it.
	-- (R78, Dec 27, Ryan: 'have him smile ... his cheeks puff up very weirdly, fix that') the LipCorner bones carry his CHEEKS, not the corners of
	-- his mouth: every smile blew them up and the mouth never moved. The smile is in the four lip bones now: each half of the mouth turned up
	-- about its middle (25 degrees his left, 21 his right) and drawn out sideways. The cheeks stay where they are
	grin={
		UpperLipL={0,-0.21644,0,0.9763,0.80652,0.002,0.17614},
		UpperLipR={0,0.18224,0,0.98325,-0.68473,0.002,0.12487},
		LowerLipL={0,-0.21644,0,0.9763,0.80652,0.002,0.17614},
		LowerLipR={0,0.18224,0,0.98325,-0.68473,0.002,0.12487},
		LidUpperL={-0.05234,0,0,0.99863,0,-0.20448,-0.00501},
		LidUpperR={-0.05234,0,0,0.99863,0,-0.20448,-0.00501},
		LidLowerL={-0.03490,0,0,0.99939,0,-0.13628,-0.00572},
		LidLowerR={-0.03490,0,0,0.99939,0,-0.13628,-0.00572},
	},

	roar={
		Jaw={0.28402,0,0,0.95882,0,1.01150,0.30664},
		LowerTeeth={0.28402,0,0,0.95882,0,0.99450,0.32364},
		LowerLipL={0.28402,0,0,0.95882,0.001,1.00250,0.29664},
		LowerLipR={0.28402,0,0,0.95882,-0.001,1.00250,0.29664},
		LipCornerL={0,0,0,1,0.002,-0.001,-0.010},
		LipCornerR={0,0,0,1,-0.002,-0.001,-0.010},
		UpperTeeth={0,0,0,1,0,-0.016,-0.017},
		UpperLipL={0,0,0,1,0.002,-0.003,0.005}, -- (R91) the lip lifts less and stays over the gum
		UpperLipR={0,0,0,1,-0.002,-0.003,0.005},
		LidUpperL={-0.07846,0,0,0.99692,0,-0.30664,0.00052},
		LidUpperR={-0.07846,0,0,0.99692,0,-0.30664,0.00052},
		NoseL={0,0,0,1,0,-0.001,0.005},
		NoseR={0,0,0,1,0,-0.001,0.005},
		BrowInnerL={0,0,0,1,-0.008,-0.004,-0.014},
		BrowInnerR={0,0,0,1,0.008,-0.004,-0.014},
		BrowOuterL={0,0,0,1,0,0,0.004},
		BrowOuterR={0,0,0,1,0,0,0.004},
		CheekL={0,0,0,1,0,-0.002,0.005},
		CheekR={0,0,0,1,0,-0.002,0.005},
	},
	-- (R48, hand-derived, NOT keyed in Blender) one closed blink. Every lid key above turns about the same pivot,
	-- worked back from their rotation and translation (t = p - R*p): y -0.1500, z 1.9484 in armature space (eye height).
	-- Positive X turns move the front of a lid DOWN (smirk's squint is +5 on the upper lid), so the upper lids turn +26
	-- to close and the lower lids -5 to rise a little to meet them. Nothing weights 'blink' yet: a caller opts in with
	-- Rig.FaceMix(a,{blink=w}) (close ~0.14 s, hold ~0.08, open ~0.22). Check it in Blender before relying on it.
	blink={
		LidUpperL={0.22495,0,0,0.97437,0,0.83894,0.26295},
		LidUpperR={0.22495,0,0,0.97437,0,0.83894,0.26295},
		LidLowerL={-0.04362,0,0,0.99905,0,-0.17039,-0.00566},
		LidLowerR={-0.04362,0,0,0.99905,0,-0.17039,-0.00566},
	},
}
if not REALISM then P.blink = nil end
return P
