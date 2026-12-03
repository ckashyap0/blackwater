--!nonstrict
-- MARTY'S SCREAM FACE (Nov 24, Ryan: 'I want it EXACTLY like the image... embed the scream in the model, use Blender,
-- make it an animation, don't put it on top'). Authored in Blender on his own face rig (Assets/Blender/
-- BW_MartyScream.blend, values from marty_scream_pose.json): the jaw drops 38 degrees, the upper lip snarls, the lip
-- corners stretch wide, the brows come down hard, and two rows of fangs (UpperTeeth on the head, LowerTeeth on the
-- jaw - hidden inside his head when his mouth is shut) slide out into his mouth. No blood, nothing gory.
-- Format = Config.MartyPeekPoses compact form {qx,qy,qz,qw, x,y,z}: the bone's deformation in Blender armature space
-- (the MartyR15 rig, metres), exactly what MartyRig.Build reads. MartyRig.Face(rig,k) plays it (k 0..1).
return table.freeze({
	Jaw={0.32557,0,0,0.94552, 0,1.16219,0.44698},
	UpperLip={0,0,0,1, 0,-0.00483,0.00846},
	LipCornerL={0,0,0,1, 0.02174,0.00242,-0.00483},
	LipCornerR={0,0,0,1, -0.02174,0.00242,-0.00483},
	BrowL={0,0,0,1, -0.00604,-0.00362,-0.01087},
	BrowR={0,0,0,1, 0.00604,-0.00362,-0.01087},
	UpperTeeth={0,0,0,1, 0,-0.03624,-0.01450},
	LowerTeeth={0.32557,0,0,0.94552, 0,1.12471,0.43609},
})
