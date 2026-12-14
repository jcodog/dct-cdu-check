package.path="CduCheck/?.lua;"..package.path
local racks,report,scan={},nil,nil
local searches=0
local timerState=coroutine.running()
local function actor(name,kind,input)
  local a={RackName=name,Kind=kind,InputSource=input,Runtime={}}
  function a:IsValid() assert(coroutine.running()==timerState); return true end
  function a:GetAddress() return name end
  function a:GetClass() return self end
  function a:GetFName() return self end
  function a:ToString() return name end
  return a
end
local gs=actor("Game")
gs.Infrastructure={GetDeviceAlerts=function() end}
local main=actor("DCTWaterMain",3)
main.WaterPressure=1
local filter=actor("WaterFilter",3,main)
filter.Runtime.DemandKW=0
local treatment=actor("WaterTreatment",3,filter)
local cryo=actor("CryoPlant",3,treatment)
cryo.Runtime={DemandKW=45,DeliveredKW=45,EffectiveKW=60}
cryo.CapacityKW=55
local sewer=actor("DCTSewer",4)
local collector=actor("DrainCollector",4,sewer)
local components={}
local function connect(consumer,source)
  local states={{Kind=4,Source=source}}
  function states:GetArrayNum() return #self end
  components[#components+1]={States=states,IsValid=function() return true end,GetOwner=function() return consumer end}
end
local repeater=actor("DrainRepeater",4,sewer)
collector.InputSource=repeater
collector.Runtime.PluggedCables=21
collector.MaxConnections=24
local isolated=actor("DrainSpare",4)
local tanks={}
for i,total in ipairs({5,8,8}) do
  local tank=actor("BufferTank"..i,3,cryo)
  tanks[i]=tank
  for j=1,total do
    local rack=actor("Rack"..i.."."..j)
    rack.CoolingSource=tank
    connect(rack,collector)
    rack.Runtime={CoolingDemandKW=10,CoolingSupplyKW=10}
    racks[#racks+1]=rack
  end
end
DCT={
  config=function() return {show_tab_panel=false,max_fault_toasts=0} end,
  key=function(_,_,fn) scan=fn end,
  game_state=function() assert(coroutine.running()==timerState); return gs end,
  find_all=function(c)
    assert(coroutine.running()==timerState); searches=searches+1
    if c=="DCTServerRack" then return racks end
    if c=="DCTCableInputsComponent" then return components end
    if c=="DCTUtilityActor" then return {collector,repeater,isolated,sewer} end
    return {}
  end,
  log=function(_,value) report=value end,
}
dofile("CduCheck/main.lua")
scan()
local function has(s) return report:find(s,1,true) end
assert(has("known rack demand 210.0 kW"))
assert(has("Cryo Plant  [21 racks]   45.0 / 45.0 / 55.0"))
assert(has("Effective capacity 60.0 kW"))
assert(has("Water pressure 1.0"))
assert(has("Buffer Tank1  [5 racks]") and has("Buffer Tank2  [8 racks]") and has("Buffer Tank3  [8 racks]"))
assert(has("Drain Collector")>has("\nDrain") and has("Sewer (outlet)"))
assert(has("Rack1.1 -> Drain Collector") and has("Drain Collector -> Drain Repeater  ports 21/24"))
assert(has("Drain Repeater -> Sewer") and has("Drain Spare -> not exposed"))
assert(not has("FIRST FAULT"))
tanks[2].bWorking=false
racks[6].Runtime.CoolingSupplyKW=3
scan()
assert(has("Buffer Tank2  [8 racks]  FIRST FAULT  Not working"))
assert(has("Rack2.1  Short 7.0 kW  |  affected via Buffer Tank2"))
assert(select(2,report:gsub("affected via Buffer Tank2",""))==8)
tanks[2].bWorking=true
racks[6].Runtime.CoolingSupplyKW=10
scan()
assert(not has("affected via") and not has("FIRST FAULT"))
print("Cooling report fixture passed: shared feed, independent kW, drains, fault and recovery.")

local panel
package.loaded.company_panel={start=function(info) panel=info end}
DCT.config=function() return {show_tab_panel=true} end
dofile("CduCheck/main.lua")
local function update()
  local task=panel.render
  local ticks=0
  while type(task)=="function" do
    local before=searches
    task=task()
    ticks=ticks+1
    assert(ticks<200,"scan failed to complete")
    assert(searches-before<=1,"multiple global lookups in a frame")
  end
  return task
end
local first=update()
local n=searches
tanks[2].bWorking=false
local second=update()
assert(n==searches and first.summary~=second.summary)
print("Cooling refresh: no repeat global searches, live fault still detected.")

assert(#first.supply==3 and #first.drain>2)
local function details(view)
  local lines={}
  for _,row in ipairs(view.supply[3].details) do
    lines[#lines+1]=table.concat(row.cells," ")
  end
  return table.concat(lines,"\n")
end
local text=details(first)
assert(select(2,text:gsub("Cryo Plant",""))==1)
assert(text:find("Buffer Tank1.-5 racks") and text:find("Buffer Tank2.-8 racks") and text:find("Buffer Tank3.-8 racks"))
assert(select(2,details(second):gsub("via Buffer Tank2",""))==8)
tanks[2].bWorking=true
assert(not details(update()):find("via Buffer Tank2"))
local events,spawn={},{}
DCT.on_spawn=function(kind,fn) spawn[kind]=fn end
DCT.on=function(name,fn) events[name]=fn end
local devices={}
DCT.find_all=function(kind)
  assert(coroutine.running()==timerState); searches=searches+1
  if kind=="DCTUtilityActor" then return devices end
  if kind=="DCTServerRack" then return racks end
  return {}
end
racks={}
dofile("CduCheck/main.lua")
local empty=update()
assert(#empty.drain==0 and empty.supply[1].cells[1]:find("No cooling"))
local air=actor("DCTCracUnit",1)
local duct=actor("DCTCoolantManifold",1,air)
local rack=actor("Starter")
rack.CoolingSource=duct
rack.Runtime={CoolingDemandKW=0,CoolingSupplyKW=0}
racks={rack}
devices={air,duct,main,sewer}
events.map_loaded()
local early=update()
assert(#early.drain==0 and #early.supply==3 and early.supply[3].cells[1]:find("Air"))
assert(early.supply[3].cells[3]=="0.0" and not details(early):find("Tank"))
local air2=actor("DCTCracUnit2",1)
local rack2=actor("Other")
rack2.CoolingSource=air2
racks={rack,rack2}
devices={air,duct,air2}
events.map_loaded()
assert(#update().supply==4)
local combiner=actor("DCTCoolantCombiner",1)
local inlet=actor("DCTCombinerInlet",1,air2)
local spare=actor("DCTCombinerInlet2",1)
combiner.Inlets={inlet,spare,GetArrayNum=function() return 2 end}
combiner.InputSource=air
duct.InputSource=combiner
local joined=update()
assert(#joined.supply==3 and joined.supply[3].cells[2]=="2")
assert(not details(joined):find("Inlet2"))
rack2.CoolingSource=nil
rack2.Runtime.CoolingRoot=air
local split=update()
assert(#split.supply==4 and split.supply[4].cells[5]=="Route unknown")
rack2.CoolingSource=duct
assert(#update().supply==3)
air.bRequiresDrain=true
assert(#update().drain>0 and details(update()):find("Drain required"))
air.bRequiresDrain=false
air.Condition=3;air.bWorking=false
assert(not details(update()):find("Not working"))
air.Condition=2
assert(details(update()):find("Broken"))
air.Condition=0;air.bWorking=true
assert(not details(update()):find("Broken"))
print("Empty, air, two lines, shared combiner, unused inlet, disconnected route, drain requirement and recovery passed.")

-- A previous map can still have valid actors and be the first game state.
local previous,current=actor("previous"),actor("current")
local oldGame,game=actor("oldGame"),actor("newGame")
game.Infrastructure=gs.Infrastructure
function oldGame:GetWorld() return previous end
function game:GetWorld() return current end
local source=actor("DCTCracUnitLarge",1)
function source:GetWorld() return current end
local oldRack=actor("Old rack")
function oldRack:GetWorld() return previous end
local large={oldRack}
for i=1,120 do
  local r=actor("R"..i)
  function r:GetWorld() return current end
  r.Runtime={CoolingDemandKW=2,CoolingSupplyKW=2}
  r.CoolingSource=source
  large[#large+1]=r
end
DCT.game_state=function() return oldGame end
DCT.find_all=function(kind)
  assert(coroutine.running()==timerState)
  searches=searches+1
  if kind=="DCTGameState" then return {oldGame,game} end
  if kind=="DCTServerRack" then return large end
  return {}
end
events.map_loaded(current)
local pending=panel.render()
local generation=panel.generation()
for i=1,8 do
  spawn.DCTServerRack()
  assert(generation==panel.generation())
  pending=pending()
end
while type(pending)=="function" do pending=pending() end
assert(pending.supply[3].cells[2]=="120" and pending.supply[3].cells[3]=="240.0")
assert(not details(pending):find("Old rack"))
events.game_ready(game)
local largeView=update()
assert(largeView.summary==pending.summary)
large[2].IsValid=function() return false end
assert(update().supply[3].cells[2]=="119")
print("Save isolation, 120-rack scan, burst spawns and destroyed cached rack passed.")
