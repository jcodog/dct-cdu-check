package.path="CduCheck/?.lua;"..package.path
local racks,report,scan={},nil,nil
local searches=0
local function actor(name,kind,input)
  local a={Kind=kind,InputSource=input,Runtime={}}
  function a:IsValid() return true end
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
  game_state=function() return gs end,
  find_all=function(c)
    searches=searches+1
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
assert(has("CryoPlant  [21 racks]   45.0 / 45.0 / 55.0"))
assert(has("Effective capacity 60.0 kW"))
assert(has("Water flow not exposed  |  pressure 1.0"))
assert(has("BufferTank1  [5 racks]") and has("BufferTank2  [8 racks]") and has("BufferTank3  [8 racks]"))
assert(has("DrainCollector")>has("\nDrain") and has("Sewer (outlet)"))
assert(has("Rack1.1 -> DrainCollector") and has("DrainCollector -> DrainRepeater  ports 21/24"))
assert(has("DrainRepeater -> Sewer") and has("DrainSpare -> not exposed"))
assert(not has("FIRST FAULT"))
tanks[2].bWorking=false
racks[6].Runtime.CoolingSupplyKW=3
scan()
assert(has("BufferTank2  [8 racks]  FIRST FAULT  OFFLINE"))
assert(has("Rack2.1  SHORT 7.0 kW  |  affected via BufferTank2"))
assert(select(2,report:gsub("affected via BufferTank2",""))==8)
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
  local task=coroutine.create(panel.render)
  local result
  repeat
    local before=searches
    local ok,value=coroutine.resume(task,coroutine.yield)
    assert(ok,value)
    assert(searches-before<=1,"multiple global lookups in a frame")
    result=value
  until coroutine.status(task)=="dead"
  return result
end
local first=update()
local n=searches
tanks[2].bWorking=false
local second=update()
assert(n==searches and first.summary~=second.summary)
print("Cooling refresh: no repeat global searches, live fault still detected.")
