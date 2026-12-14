local graph = require("systems")
local cfg = DCT.config({ show_tab_panel = true, max_fault_toasts = 3, panel_refresh_ms = 1200 })
local function whole(value, min, max, step, fallback)
  if type(value) ~= "number" or value < min or value > max or (value - min) % step ~= 0 then
    return fallback
  end
  return math.floor(value)
end
local max_fault_toasts = whole(cfg.max_fault_toasts, 0, 3, 1, 3)
local panel_refresh_ms = whole(cfg.panel_refresh_ms, 600, 3600, 150, 1200)
local function try(f) local ok,v=pcall(f); if ok then return v end end
local function valid(o) return o and try(function() return o:IsValid() end)==true end
local function get(o,k)
  if o==nil then return end
  local v=try(function() return o[k] end)
  if type(v)=="userdata" then
    local ty=try(function() return v:type() end)
    if ty=="RemoteUnrealParam" or ty=="LocalUnrealParam" then return try(function() return v:get() end) end
  end
  return v
end
local function str(v)
  if type(v)=="string" then return v end
  if v~=nil then return try(function() return v:ToString() end) end
end
local function id(o) return valid(o) and try(function() return tostring(o:GetAddress()) end) or nil end
local function class(o) return try(function() return o:GetClass():GetFName():ToString() end) or "Unknown" end
local enumCache={}
local function enum(kind,n)
  if n==nil then return end
  if type(n)~="number" then return str(n) end
  local key=kind..tostring(n)
  if enumCache[key] then return enumCache[key] end
  local e=try(function() return StaticFindObject("/Script/AITycoon."..kind) end)
  local s=valid(e) and try(function() return e:GetNameByValue(n):ToString() end)
  if s and s~="None" then enumCache[key]=s:match("([^:]+)$") or s end
  if kind=="EDCTDeviceCondition" and not enumCache[key] then
    enumCache[key]=({[0]="Ok","Warning","Broken","Starting"})[n]
  end
  return enumCache[key]
end
local warned={}
local function missing(key)
  if not warned[key] then warned[key]=true;DCT.warn("Field unavailable: %s",key) end
end
local function notify(s)
  local sub=FindFirstOf("BaquSteamMPSubsystem")
  if valid(sub) then pcall(function() sub:PushNotification(FText(s),0) end) end
end
local inventory,ready,worldKey={},nil,nil
local function resetInventory() inventory={} end
if DCT.on then
  DCT.on("map_loaded",function(world) ready=nil; worldKey=id(world); resetInventory() end)
  DCT.on("game_ready",function(gs)
    if not valid(gs) then return end
    ready=gs
    worldKey=id(try(function() return gs:GetWorld() end))
    resetInventory()
  end)
end
if DCT.on_spawn then
  for _,kind in ipairs({"DCTServerRack","DCTUtilityActor","DCTCableInputsComponent","DCTCoolantDistributionUnit","DCTBuildingPipe","DCTWaterMain","DCTSewer"}) do
    DCT.on_spawn(kind,resetInventory)
  end
end
local function snapshot(pause)
  -- Ctrl+F4 always performs a fresh scan. The page amortizes global object
  -- discovery and reads current telemetry and cable links on every refresh.
  local cache=pause and inventory or {}
  local function actors(kind)
    local entry=cache[kind]
    if not pause or not entry or os.time()-entry.at>=15 then
      if pause then pause() end
      entry={at=os.time(),list=DCT.find_all(kind)}
      cache[kind]=entry
    end
    return entry.list
  end
  local work=0
  local function batch()
    work=work+1
    if pause and work>=6 then work=0; pause() end
  end
  local nodes,alerts={},{}
  local gs=valid(ready) and ready or cache.state
  if not valid(gs) then gs=DCT.game_state(); cache.state=gs end
  if not valid(gs) then return nodes,{},alerts,{} end
  local world=id(try(function() return gs:GetWorld() end))
  if worldKey and worldKey~=world then return nodes,{},alerts,{} end
  local function here(o) return valid(o) and (not world or id(try(function() return o:GetWorld() end))==world) end
  local infra=get(gs,"Infrastructure")
  local list={}
  local function addAlert(a)
    local device=id(get(a,"Device")) or id(get(a,"Actor"))
    if not device then return end
    local cause=enum("EDCTAlertCause",get(a,"Cause"))
    local m,h=str(get(a,"Message")),str(get(a,"Hint"))
    if not alerts[device] then alerts[device]={} end
    local label=m and m~="" and m or cause
    if label then alerts[device][#alerts[device]+1]=label..((h and h~="") and (" | "..h) or "") end
  end
  local ok=pcall(function() infra:GetDeviceAlerts(list) end)
  if not ok then missing("Infrastructure.GetDeviceAlerts") end
  for _,v in pairs(list) do
    local ty=try(function() return v:type() end)
    if ty=="TArray" then
      pcall(function() v:ForEach(function(_,x) addAlert(try(function() return x:get() end) or x) end) end)
    elseif type(v)=="table" and v[1]~=nil then
      for _,a in ipairs(v) do addAlert(a) end
    else addAlert(v) end
  end
  -- Live water and drain links are stored on the consumer component.
  -- The similarly named save fields are not present on every live actor.
  local entries=actors("DCTCableInputsComponent")
  local inputs=cache.inputs
  if cache.entries~=entries then
    inputs={}
    for _,component in ipairs(entries) do
      batch()
      local owner=valid(component) and try(function() return component:GetOwner() end)
      if not valid(owner) and valid(component) then owner=try(function() return component:GetOuter() end) end
      local key=id(owner)
      if key then
        inputs[key]=inputs[key] or {}
        inputs[key][#inputs[key]+1]=component
      end
    end
    cache.entries,cache.inputs=entries,inputs
  end
  -- Queue upstream actors instead of keeping live Unreal structs across yields.
  local queue,queued,inletOwner={},{},{}
  local function add(o,rack,drainOnly)
    local key=id(o)
    if key and not queued[key] then
      if not here(o) then return end
      queued[key]=true
      queue[#queue+1]={actor=o,id=key,rack=rack,drain=drainOnly}
    end
    return key
  end
  cache.classes=cache.classes or {}
  local function readActor(o,rack,drainOnly)
    local key=id(o)
    if not key then return end
    if nodes[key] then return key end
    local c=cache.classes[key] or class(o)
    cache.classes[key]=c
    local rt=get(o,"Runtime")
    local n={class=c,rack=rack,up={},drain={},drainOnly=drainOnly,cdu=c:find("CoolantDistributionUnit",1,true)~=nil}
    nodes[key]=n
    local lower=c:lower()
    n.waterMain=lower:find("watermain",1,true)~=nil
    n.sewer=lower:find("sewer",1,true)~=nil or lower:find("drainoutlet",1,true)~=nil
    local custom=str(get(o,rack and "CustomRackName" or "CustomName"))
    local label=rack and str(get(o,"RackName"))
    n.inlet=lower:find("combinerinlet",1,true)~=nil
    n.air=lower:find("crac",1,true) or lower:find("aircondition",1,true)
    n.duct=lower:find("airduct",1,true)
    n.liquid=lower:find("buffertank",1,true) or lower:find("cryoplant",1,true)
    local device=c:gsub("^BP_DCT_",""):gsub("^DCT",""):gsub("_C$",""):gsub("(%l)(%u)","%1 %2")
    n.name=(custom and custom~="" and custom) or (label and label~="" and label)
      or (rack and "Rack" or n.cdu and "CDU" or n.inlet and "Inlet" or device)
    local kind=not rack and get(o,"Kind")
    n.drainOnly=drainOnly or n.sewer or kind==4
    drainOnly=n.drainOnly
    if drainOnly then n.ports,n.limit=get(rt,"PluggedCables"),get(o,"MaxConnections") end
    n.water=n.waterMain or kind==3
    if n.water or drainOnly then n.pressure=get(o,"WaterPressure") end
    n.requiresDrain=not rack and get(o,"bRequiresDrain")==true
    if rack then
      n.condition=enum("EDCTDeviceCondition",get(o,"Condition"))
      n.demand,n.supply=get(rt,"CoolingDemandKW"),get(rt,"CoolingSupplyKW")
    else
      local cooling=n.cdu or kind==1 or lower:find("buffertank",1,true)
        or lower:find("cryoplant",1,true)
      if cooling then
        -- UE4SS may return a non-numeric wrapper for a missing property.
        -- Use the actual utility counters first, keeping zero readings.
        n.demand=get(rt,"DemandKW")
        n.supply=get(rt,"DeliveredKW")
        n.capacity=get(o,"CapacityKW")
        if type(n.demand)~="number" then n.demand=get(o,"CoolingDemandKW") end
        if type(n.supply)~="number" then n.supply=get(o,"CoolingSupplyKW") end
        if type(n.capacity)~="number" then
          n.capacity=get(o,"CoolingCapacityKW")
          if type(n.capacity)~="number" then n.capacity=try(function() return o:GetCoolingCapacityKW() end) end
        end
        n.effective=get(rt,"EffectiveKW")
      end
      n.working=get(o,"bWorking")
      n.condition=enum("EDCTDeviceCondition",get(o,"Condition"))
      if n.cdu then
        n.problem=enum("EDCTWaterStageProblem",get(o,"Problem"))
        n.quality,n.served=get(o,"InputQuality"),get(o,"Served")
        for _,field in ipairs({"bWorking","Problem","InputQuality","Served"}) do
          if get(o,field)==nil then missing(c.."."..field) end
        end
      end
    end
    local fields=rack and {"CoolingSource","WaterSource"} or {"InputSource","InputSource1","InputSource2","InputSource3","InputSource4","WaterSource"}
    local linked={}
    local function link(parent,links)
      if parent and parent~=key and not linked[parent] then
        linked[parent]=true
        links[#links+1]=parent
      end
    end
    for _,f in ipairs(fields) do
      local parent=add(get(o,f),false,drainOnly)
      link(parent,drainOnly and n.drain or n.up)
    end
    local function readInputs(component)
      local states=get(component,"States")
      local count=try(function() return states:GetArrayNum() end) or 0
      for i=1,count do
        local state=try(function() return states[i] end)
        local source=get(state,"Source")
        local kind=valid(source) and get(source,"Kind") or get(state,"Kind")
        if kind==4 then
          link(add(source,false,true),n.drain)
        elseif not drainOnly and (kind==1 or kind==3) then
          link(add(source,false,false),n.up)
        end
      end
    end
    local connected=false
    for _,component in ipairs(inputs[key] or {}) do
      if valid(component) then readInputs(component); connected=true end
    end
    if not connected then
      local direct=get(o,"Inputs")
      if valid(direct) then readInputs(direct) end
    end
    local drain=add(get(o,"DrainSource"),false,true)
    link(drain,n.drain)
    -- CoolingRoot is a summary, never a direct edge.
    if not n.inlet and lower:find("combiner",1,true) then
      local ports=get(o,"Inlets")
      for i=1,try(function() return ports:GetArrayNum() end) or 0 do
        local inlet=try(function() return ports[i] end)
        if valid(inlet) then
          local inletKey=add(inlet,false,drainOnly)
          if inletKey then inletOwner[inletKey]=key end
        end
      end
    end
    if n.inlet then
      local owner=try(function() return o:GetOwner() end)
      if valid(owner) and class(owner):lower():find("combiner",1,true) then
        n.combiner=add(owner,false,drainOnly)
      end
    end
    return key
  end
  for _,o in ipairs(actors("DCTServerRack")) do batch(); add(o,true) end
  for _,o in ipairs(actors("DCTCoolantDistributionUnit")) do batch(); add(o,false) end
  -- Keep the supply side visible when a broken link separates it from all racks.
  for _,className in ipairs({"DCTUtilityActor","DCTBuildingPipe","DCTWaterMain","DCTSewer"}) do
    for _,o in ipairs(actors(className)) do
      batch()
      local kind=valid(o) and get(o,"Kind")
      if kind==1 or kind==3 or kind==4 then add(o,false,kind==4) end
    end
  end
  local i=1
  while i<=#queue do
    if pause and i%2==1 then pause() end
    local item=queue[i]
    readActor(item.actor,item.rack,item.drain)
    i=i+1
  end
  for j,entry in ipairs(queue) do
    if pause and j%16==1 then pause() end
    if not valid(entry.actor) then nodes[entry.id]=nil end
  end
  for key,n in pairs(nodes) do
    local owner=nodes[n.combiner or inletOwner[key]]
    if owner and (#n.up>0 or #n.drain>0) then
      local edges=n.drainOnly and owner.drain or owner.up
      local exists=false
      for _,v in ipairs(edges) do if v==key then exists=true end end
      if not exists then table.insert(edges,key) end
    end
  end
  -- A disconnected actor may have disappeared between scan slices.
  for _,node in pairs(nodes) do
    for _,links in ipairs({node.up,node.drain}) do
      for j=#links,1,-1 do if not nodes[links[j]] then table.remove(links,j) end end
    end
  end
  if pause then pause() end
  local units=0
  local function step()
    units=units+1
    if pause and units>=96 then units=0; pause() end
  end
  local rows,groups=graph.build(nodes,cache,step)
  return nodes,rows,alerts,groups,step
end

local lines=require("overview")
local routes=require("routes")
local fault=require("fault")

DCT.key("F4",{"CONTROL"},function()
  local nodes,rows,alerts=snapshot()
  local report=lines(nodes,rows,alerts)
  DCT.log("%s",report)
  if max_fault_toasts == 0 then return end
  local count=0
  for key,n in pairs(nodes) do
    local problem=fault(n,rows[key])
    if n.cdu and (problem or alerts[key]) and count<max_fault_toasts then
      local text=n.name..": "..((alerts[key] or {})[1] or problem)
      count=count+1
      DCT.after(350*count,function() notify(text) end)
    end
  end
  if count==0 then notify("No active CDU fault reported. Full system trace in UE4SS.log.") end
end)

if cfg.show_tab_panel ~= false then
  require("company_panel").start({
    order=1,title="Cooling",first="Cooling",second="Drainage",headers=2,refresh=panel_refresh_ms,
    subtitle="Supply lines and rack cooling",glyph=0xEB3B,
    generation=function() return inventory end,
    render=function(pause)
      local nodes,rows,alerts,groups,step=snapshot(pause)
      return routes(nodes,rows,alerts,groups,step)
    end,
  })
end
