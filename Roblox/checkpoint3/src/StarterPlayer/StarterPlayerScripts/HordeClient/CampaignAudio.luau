local ContentProvider=game:GetService("ContentProvider")
local SoundService=game:GetService("SoundService")

local Audio={}
local sounds={}
local mix={}
local last={}
local fieldPriority=0
local fieldUntil=0
local scene
local resultSequence=0

local library={
 Click="rbxasset://sounds/volume_slider.ogg",
 Steps="rbxasset://sounds/action_footsteps_plastic.mp3",
 Thud="rbxasset://sounds/action_jump_land.mp3",
 Blade="rbxassetid://12222216",
}

-- Shared sources are reused with short playback ranges and distinct tuning.
local cues={
 ui={asset="Click",voice="Interface",rate=1.35,volume=.18,length=.13,gap=.085},
 select={asset="Click",voice="Field",rate=.87,volume=.26,length=.22,priority=1,gap=.12},
 move={asset="Steps",voice="Field",rate=.94,volume=.18,length=.46,priority=2,gap=.19},
 march={asset="Steps",voice="Field",rate=.75,volume=.23,length=.60,priority=2,gap=.22},
 bow={asset="Steps",voice="Field",rate=1.66,volume=.21,length=.16,priority=3,gap=.16},
 impact={asset="Blade",voice="Field",rate=.84,volume=.25,length=.30,priority=4,gap=.18},
 recruit={asset="Click",voice="Field",rate=1.47,volume=.34,length=.52,priority=3,gap=.25},
 build={asset="Thud",voice="Field",rate=.64,volume=.32,length=.26,priority=3,gap=.23},
 develop={asset="Click",voice="Field",rate=.78,volume=.38,length=.43,priority=4,gap=.28},
 trade={asset="Click",voice="Interface",rate=1.62,volume=.31,length=.19,gap=.17},
 claim={asset="Click",voice="Field",rate=1.12,volume=.37,length=.56,priority=3,gap=.21},
 turn={asset="Click",voice="Signal",rate=.69,volume=.31,length=.42,gap=.25},
}

local function newSound(name,bus)
 local sound=Instance.new("Sound")
 sound.Name=name
 sound.Volume=0
 sound.SoundGroup=mix[bus].group
 sound.Parent=sounds.root
 sounds[name]=sound
 return sound
end

function Audio.init()
 local root=Instance.new("Folder")
 root.Name="HordeAudio"
 root.Parent=SoundService
 sounds.root=root
 for name,volume in pairs({Music=.42,Effects=.68}) do
  local group=Instance.new("SoundGroup")
  group.Name="Horde"..name
  group.Volume=volume
  group.Parent=SoundService
  mix[name]={group=group,level=volume,muted=false}
 end
 for _,name in ipairs({"Interface","Field","Signal"}) do newSound(name,"Effects") end
 task.spawn(function()
  local ids={}
  for _,id in pairs(library) do table.insert(ids,id) end
  local ok,reason=pcall(function() ContentProvider:PreloadAsync(ids) end)
  if not ok then warn("[HORDE] Audio preload: "..tostring(reason)) end
 end)
end

function Audio.level(bus)
 return mix[bus].level,mix[bus].muted
end
function Audio.adjust(bus,step)
 local channel=mix[bus]
 channel.level=math.clamp(math.round((channel.level+step)*100)/100,0,1)
 channel.group.Volume=channel.muted and 0 or channel.level
end
function Audio.mute(bus)
 local channel=mix[bus]
 channel.muted=not channel.muted
 channel.group.Volume=channel.muted and 0 or channel.level
end
function Audio.scene(nextScene)
 if scene==nextScene then return end
 scene=nextScene
 if scene~="field" and sounds.Field then sounds.Field:Stop() end
 if scene~="result" then resultSequence+=1 end
end

local function play(voice,asset,rate,volume,length)
 local sound=sounds[voice]
 sound:Stop()
 sound.SoundId=library[asset]
 sound.PlaybackRegionsEnabled=true
 sound.PlaybackRegion=NumberRange.new(0,length)
 sound.PlaybackSpeed=rate
 sound.Volume=volume
 sound:Play()
end

function Audio.cue(kind)
 if not sounds.root or mix.Effects.group.Volume==0 then return end
 local cue=cues[kind]
 if not cue then return end
 local now=os.clock()
 if now-(last[kind] or -10)<cue.gap then return end
 if cue.voice=="Field" then
  if now<fieldUntil and cue.priority<fieldPriority then return end
  fieldPriority=cue.priority
  fieldUntil=now+cue.length/cue.rate
 end
 last[kind]=now
 play(cue.voice,cue.asset,cue.rate,cue.volume,cue.length)
end

function Audio.outcome(win)
 resultSequence+=1
 local token=resultSequence
 sounds.Field:Stop()
 local phrase=win and {1,1.26,1.5,2} or {.98,.82,.65}
 for index,pitch in ipairs(phrase) do
  task.delay((index-1)*(win and .15 or .21),function()
   if resultSequence~=token or mix.Effects.group.Volume==0 then return end
   local length=index==#phrase and .56 or .19
   play("Signal","Click",pitch,.31,length)
  end)
 end
end
return Audio
