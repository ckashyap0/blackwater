--!nonstrict
-- (Dec 13, package D) L1 LOG PAGES, client side (vault Research/'Dec13 - Horror Research and Floor 3 Beat Map', L1).
-- The pages themselves are server side (GameServer.Floors.F3LogPages: 3 of 8 per run on LogAnchors, READ PAPER opens
-- the existing paper reader, saved across runs). This thread only tells the hook clock that a page was read
-- (player attribute BW3LogPageAt), so a page counts as the minute's hook (kind M/R) and no filler lands on top of it.
local B={id='logpages',kind='M',noSkip=true,ledger=false}
function B.Start(ctx)
 local p=ctx.player
 local last=p:GetAttribute('BW3LogPageAt')
 while ctx.alive() do
  local at=p:GetAttribute('BW3LogPageAt')
  if at~=last then last=at;if at then ctx.hook('page');ctx.log('page read') end end
  task.wait(.5)
 end
end
return B
