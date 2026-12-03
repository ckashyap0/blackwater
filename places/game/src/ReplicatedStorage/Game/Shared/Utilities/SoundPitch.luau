--!strict
-- SOUND PITCH (Nov 23, Ryan: 'stop my sound effects from getting annoying, please randomize the pitch of every hit,
-- footstep, and pickup, from 0.92 to 1.08'). The one place that range lives. Every footstep, hit, pickup and drop
-- in the game plays at its base speed times a random 0.92-1.08.
--   Pitch.Get(base)      -> base * random(0.92..1.08)
--   Pitch.Apply(sound,b) sets sound.PlaybackSpeed = Pitch.Get(b) and returns the sound
local Pitch={MIN=.92,MAX=1.08}
function Pitch.Get(base:number?):number return (base or 1)*(Pitch.MIN+math.random()*(Pitch.MAX-Pitch.MIN)) end
function Pitch.Apply(s:Sound,base:number?):Sound s.PlaybackSpeed=Pitch.Get(base);return s end
return Pitch
