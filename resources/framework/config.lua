
Config = {}
Config.MaxCharacters = 3
Config.IdentifierPriority = { 'license2', 'license', 'fivem' }
Config.MaxNameLength = 24
Config.ApplyFreemodeModel = true

Config.JobCodes = { Civ = 0, Medic = 1, Cop = 2 }

Config.Ranks = {
  Civ = { 'Civilian' },
  Medic = { 'EMT','Paramedic','Senior Paramedic','Doctor','Chief Medical Officer' },
  Cop = { 'Cadet','Officer','Sergeant','Lieutenant','Captain','Commander','Chief of Police' },
}

function Config.GetTitle(job, rank)
  job  = tonumber(job)  or 0
  rank = tonumber(rank) or 0
  if job == Config.JobCodes.Cop then
    return Config.Ranks.Cop[rank + 1] or Config.Ranks.Cop[1]
  elseif job == Config.JobCodes.Medic then
    return Config.Ranks.Medic[rank + 1] or 'Medic'
  end
  return 'Civilian'
end

-- ===== Paychecks (per 10 minutes) =====
-- Base per-job amounts
Config.Pay = {
  [Config.JobCodes.Civ]   = 250,
  [Config.JobCodes.Medic] = 750,
  [Config.JobCodes.Cop]   = 800,
}
-- Optional rank overrides (0-based rank indexes)
Config.PayByRank = {
  [Config.JobCodes.Medic] = { [0]=600, [1]=700, [2]=800, [3]=900, [4]=1100 },
  [Config.JobCodes.Cop]   = { [0]=650, [1]=750, [2]=850, [3]=950, [4]=1100, [5]=1300, [6]=1500 },
}

Config.Camera = { Distance=2.2, MinDistance=1.0, MaxDistance=4.0, Height=0.7, FOV=50.0, DragSensitivity=0.25, ZoomStep=0.12 }
Config.Lobby = { UseRoutingBuckets=true, PreviewFallback={ x=-2000.0, y=-2000.0, z=120.0, heading=0.0 } }
Config.Spawns = {
  Civ = { {label='Legion Square',x=215.76,y=-810.05,z=30.73,heading=160.0}, {label='LSIA (Airport)',x=-1040.7,y=-2749.2,z=21.36,heading=60.0}, {label='Paleto Bay',x=-132.73,y=6420.76,z=31.92,heading=45.0} },
  Medic = { {label='Pillbox Hospital',x=307.54,y=-594.86,z=43.28,heading=70.0}, {label='Sandy Medical',x=1834.3,y=3676.0,z=34.28,heading=30.0} },
  Cop = { {label='MRPD',x=441.04,y=-981.92,z=30.69,heading=90.0}, {label='Sandy Shores PD',x=1853.3,y=3689.5,z=34.27,heading=210.0}, {label='Paleto Bay PD',x=-447.2,y=6013.0,z=31.72,heading=45.0} },
}
