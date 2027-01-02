# R93-R94 (Ryan, Dec 29): Spook Token on players, revive coin
- Lobby: Roblox ProximityPrompt (E, hold .4, like the secret door) on the nearest player: SCARE <name>. No token: shows the price, opens the purchase.
- Game: SCARE beside BACK while watching a teammate (same buying rule). J on a floor is still a random teammate.
- Scare: `Shared.Utilities.SpookScare` + `ReplicatedStorage.Game.SpookMarty` (poses as CFrame attributes in Keys) + `StarterGui.SpookToken.Stage`. Same files in both places. 4.0 s in the lobby, 2.5 s in a run.
- Server (`TokenService`): checks reach / same run / alive, not while Marty is after somebody, 12 s per sender, 20 s per target (`TokenConfig` Reach, Rest). A refusal costs nothing.
- Revive: `ReviveOfferController:_Animate` runs every frame the button is up, also while the click is being answered.
- Lobby `Bootstrap` in Studio is ahead of git (Chinmay's OfferController): only the SpookController lines were added there; git's lobby Bootstrap was NOT updated.
- Tested solo with stand-ins. Not tested: two real players, phone, controller.
