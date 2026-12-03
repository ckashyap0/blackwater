--!strict
-- Active Chunk 6 defaults; tuning remains provisional until playtesting.
local Freeze = require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
return Freeze({ DesignStatus = "Provisional", DownedSeconds = 30, -- (Nov 22 e, Ryan: 'down for 30 seconds')
	ReviveOfferSeconds = 25, -- (Nov 22 e) after dying: how long the revive screen (token / Extra Life pass) stays up
	ReviveHoldSeconds = 4, RevivesPerFloor = 1, ProtectionSeconds = 3,
	ReturnPolicy = "NextFloor", SoloSelfRevive = false })
