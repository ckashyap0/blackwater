--!strict
-- (R81, Ryan: 'make him actually grab your flashlight, it's just like an overlay') your torch while it is in somebody else's hand. Client only.
-- EquipmentController fills in Frame (where the torch in your hand is, full size) and Make (a full-size copy of it) every frame, and while On
-- is true it stops drawing the one in your hand and shines the beam from Beam instead, K 0..1 of the way, Dim times as bright.
-- The torch never goes out. Utilities.F3Fresh Torch is the only one that sets On; its clean-up always gives the torch back.
export type Hold = { On: boolean, K: number, Dim: number, Beam: CFrame, Frame: CFrame?, Make: (() -> Model)?, Release: (Hold) -> () }
local H: Hold = {
	On = false,
	K = 0,
	Dim = 1,
	Beam = CFrame.identity,
	Frame = nil,
	Make = nil,
	Release = function(self: Hold)
		self.On = false
		self.K = 0
		self.Dim = 1
	end,
}
return H
