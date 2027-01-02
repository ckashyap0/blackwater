--!strict
-- LEVEL 4: MAIN CONTROL ROOM. Shared by the server floor (Level4Floor) and the client
-- (ControlRoomController / ObjectiveController). All player-facing text is plain and short.
local Freeze=require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
return Freeze({
 KeycardItemId='BW4Keycard',KeycardSocketId='BW4CardReader',KeycardKind='Keycard',
 -- the jobs on the crew's list once the server room is open (any order, any crew member)
 Jobs={
  {id='Upload',name='Upload the security logs',room='Server Room',target='UploadTerminal',label='UPLOAD LOGS'},
  {id='Wires',name='Reconnect the field wiring',room='Wiring Room',target='WirePanel',label='CONNECT WIRE'},
  {id='Breakers',name='Flip the breakers in order',room='Control Room',target='BreakerHit',label='PULL'},
  {id='Dials',name='Set the pump dials',room='Control Room',target='DialDesk',label='SET DIALS'},
  {id='Radio',name='Tune the radio',room='Monitoring',target='RadioSet',label='TUNE RADIO'},
 },
 Text={
  Keycard='Find the keycard',
  KeycardIn='Find the keycard: look in the %s', -- (Nov 13) the room it turned up in this round
  KeycardCarried='Put the keycard in the Server Room door',
  KeycardTeammate='Help your teammate get the keycard to the Server Room door',
  Jobs='Get the core ready to restart: do the jobs on your list (%d/%d)', -- (R113: "on the board" once the lamp board of plan item B1 hangs there)
  Reboot='Every light went out. Restart the core in the Core Room',
  Rebooting='Stay in the core room while it restarts (%d%%)',
  RebootAlone='Get back to the core room! It stops without you (%d%%)',
  RebootWaitCrew='Everyone has to be in the core room first (%d/%d)', -- (Nov 22 e) the RESTART button
  -- (R64, A4) one idle player never holds up the crew; (A12) the lift waits for someone who is down
  WaitingFor='Waiting for %s',
  IdleCore='Your crew is restarting the core. Moving you in %d',
  IdleLift='Your crew is in the lift. Moving you in %d',
  LiftDown='%s is down. Help them, or wait %d s',
  WireFirst='Take a wire on the left first', -- (R64, C3) CONNECT pressed with nothing in the hand
  Lift='Get in the lift and go down',
  Chase='...', -- (Nov 22 d, Ryan) the run back to the lift, with him behind you
 },
 RebootSeconds=28,RebootDrain=2.5,RebootLeavePenalty=2, -- % lost per second while nobody is near; (Nov 25 f) and at once when the room empties
 -- (Nov 22 c, Ryan: 'I was inside the zone and it was decreasing - I was near the corner') the restart zone is the
 -- WHOLE core room now, not a 16-stud circle round the console: a box, as offsets from the RebootZone part
 -- {minX,minY,minZ, maxX,maxY,maxZ} (the room's inside faces; the floor moves, so never world positions)
 RebootRoom={-39.5,-14,-4.4,39.5,17,27.6},
 DialTolerance=7,UploadSeconds=6,
 -- (R64) where the crew stands: four slots just inside the core room door, {x,z} from the RebootZone part (A4, and A1 later)
 Chase={Slots={{-4.5,24.9},{-1.5,24.9},{1.5,24.9},{4.5,24.9}}},
 -- (R64, A12, Q6) no paid revive on this floor until the chase has passed its test. Lives and tokens you own still work
 PaidReviveHere=false,
 -- (R64, C1 to C3) the job is done with the hands on the machine (Floors.F4Machines) in place of its window. Each one stays
 -- off until its model stands on the floor AND Ryan's job scare works without a window. The server decides once per run
 -- and publishes Machine<id>=true on the floor. In Studio the workspace attribute BWMachines=true turns on all three.
 Machines={Dials=false,Radio=false,Wires=false},
 DialNotches={10,26,42,58,74,90}, -- what one turn of a knob steps through (needle values, 0 to 100)
 -- (R64) the rooms as boxes {name, x from, x to, z from, z to} in the authored place; Utilities.F4Rooms turns a position
 -- on the moved floor back into these. RoomsAnchor: x,z of the RebootZone part in the same numbers
 RoomsAnchor={0,-179.1},
 Rooms={
  {'Vestibule',-8,8,-24,-8},{'Spine north',-8,8,-56,-24},{'Hall A',-88,88,-72,-56},{'Hall B',-88,88,-136,-120},
  {'West corridor',-72,-56,-120,-72},{'East corridor',56,72,-120,-72},{'Control Room',-24,24,-120,-72},
  {"Supervisor's Office",-56,-24,-104,-72},{'Store Room',-56,-24,-120,-104},{'Records Office',24,56,-104,-72},
  {'Locker Room',24,56,-120,-104},{'Server Room',-152,-88,-96,-40},{'Wiring Room',-120,-88,-136,-104},
  {'Monitoring',88,120,-88,-56},{'Break Room',88,120,-136,-104},{'Spine south',-8,8,-152,-136},{'Core Room',-40,40,-184,-152},
 },
 -- (R64, A7) seconds after the blackout that the work light over the restart button comes on
 RebootLampDelay=1.5,
 -- RADIO CALLS (subtitles are on since R41, owner Nov 16)
 -- what comes over the radios and the PA (who: 'Marty' calm/creepy, 'Mercer' a faint warning)
 Radio={
  Arrival={who='Marty',style='calm',delay=10,text="Hello? ...This is Marty. You made it to Level Four. Good. The control room's a mess. Fix it up, then keep going down. I'll be waiting."},
  DoorOpen={who='Marty',style='calm',text="Nice work. The server room's full of old files. They should have cleared those out years ago."},
  Tuned={who='Marty',style='creepy',text="There you are. You found my channel... Keep it tuned here. It's easier when you can hear me."},
  RebootHalf={who='Marty',style='glitch',text="There it goes... Don't stop now. Stay close until it's all the way back on."},
  RebootDone={who='Marty',style='creepy',text="...Fine. Come down, then. I'm always one floor down."},
  Ambient={
   {who='Mercer',style='faint',text="...if you can hear this... don't answer him..."},
   {who='???',style='faint',text='...3:12... 3:12... 3:12...'},
   {who='Mercer',style='faint',text="...he isn't the manager. There IS no manager..."},
   {who='Marty',style='creepy',text='...I can hear you working. Keep going.'},
   {who='???',style='faint',text='(water, dripping... something breathing)'},
  },
 },
 RadioFrequencies={91.3,96.5,99.1,102.7,104.7,106.9},
 -- the core restart cut (Config.Cinematics.Level4.CoreRestart): its length, and when the core lights come up in it
 CoreCutSeconds=8.1,CoreLightsAt=2.35, -- (Nov 29: the new 3-shot cut, 7.4 s + fades; the core catches 2.0 s into the shots)
 -- set-piece beats the floor stamps (Beat_<name>); every client plays these (SetPieceController)
 Beats={
  -- halfway through the restart the core strains
  RebootHalf={
   {fx='Shake',amp=.2,seconds=1},
   {fx='Burst',ref='CoreCap',kind='Steam',seconds=3},
   {fx='Sound',ref='CoreCap',sound='Hiss',volume=.4,speed=.9,life=3},
  },
  -- the core catches: plays under the cut
  CoreOnline={
   {fx='Shake',amp=.18,seconds=1.6,at=1.2}, -- (gentle: a shake rolls the camera inside the cut)
   {fx='Sound',ref='RebootZone',id='rbxassetid://9112889325',volume=.7,speed=.7,life=6,at=1},
   {fx='Burst',ref='CoreCap',kind='Steam',seconds=5,at=1.4},
   {fx='Sound',ref='RebootZone',sound='Burst',volume=.5,speed=.8,life=3,at=1.4},
  },
 },
})
