--!strict
-- FLOOR PAY, to everyone still in the run. (R97) Clearing a floor is worth more than one hidden coin pile (25).
-- (R101) Floor 2 is built: 75. Floor 1 is still a placeholder, so its pay stays low until it is built.
local Freeze = require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
return Freeze({ DesignStatus = "Provisional", FloorRewards = {
	[5]=25, [4]=40, [3]=60, [2]=75, [1]=35 }, EscapeBonus = 40,
	PersistentStatUpgrades = false, OutfitUnlocks = false })
