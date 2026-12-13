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
  local v=try(function() return o[k] end)
  if type(v)=="userdata" then
    local ty=try(function() return v:type() end)
    if ty=="RemoteUnrealParam" or ty=="LocalUnrealParam" then return try(function() return v:get() end) end
  end
  return v
end
local function str(v) return type(v)=="string" and v or try(function() return v:ToString() end) end
local function id(o) return valid(o) and try(function() return tostring(o:GetAddress()) end) or nil end
local function name(o) return try(function() return o:GetFName():ToString() end) or "Unknown device" end
local function class(o) return try(function() return o:GetClass():GetFName():ToString() end) or "Unknown" end
local function enum(kind,n)
  if type(n)~="number" then return str(n) end
  local e=StaticFindObject("/Script/AITycoon."..kind)
  local s=valid(e) and try(function() return e:GetNameByValue(n):ToString() end)
  return s and s~="None" and (s:match("([^:]+)$") or s) or tostring(n)
end
local warned={}
local function missing(key)
  if not warned[key] then warned[key]=true;DCT.warn("Field unavailable: %s",key) end
end
local function fmt(n) return type(n)=="number" and string.format("%.1f",n) or "?" end
local function notify(s)
  local sub=FindFirstOf("BaquSteamMPSubsystem")
  if valid(sub) then pcall(function() sub:PushNotification(FText(s),0) end) end
end
local function snapshot()
  local nodes,alerts={},{}
  local gs=DCT.game_state()
  if not valid(gs) then return nodes,{},alerts end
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
  local function add(o,rack,drainOnly)
    local key=id(o)
    if not key then return end
    if nodes[key] then return key end
    local c=class(o)
    local rt=rack and get(o,"Runtime") or nil
    local n={name=name(o),class=c,rack=rack,up={},drain={},edgeLabels={},cdu=c:find("CoolantDistributionUnit",1,true)~=nil}
    nodes[key]=n
    local lower=c:lower()
    n.waterMain=lower:find("watermain",1,true)~=nil
    n.sewer=lower:find("sewer",1,true)~=nil or lower:find("drainoutlet",1,true)~=nil
    n.pressure=get(o,"WaterPressure")
    if rack then
      n.demand,n.supply=get(rt,"CoolingDemandKW"),get(rt,"CoolingSupplyKW")
    else
      n.demand=get(o,"CoolingDemandKW")
      n.supply=get(o,"CoolingSupplyKW")
      n.capacity=try(function() return o:GetCoolingCapacityKW() end) or get(o,"CoolingCapacityKW")
      n.working,n.problem=get(o,"bWorking"),enum("EDCTWaterStageProblem",get(o,"Problem"))
      n.quality,n.served=get(o,"InputQuality"),get(o,"Served")
      n.condition=enum("EDCTUtilityCondition",get(o,"Condition"))
      if n.cdu then
        for _,field in ipairs({"bWorking","Problem","InputQuality","Served"}) do
          if get(o,field)==nil then missing(c.."."..field) end
        end
      end
    end
    local fields=rack and {"CoolingSource"} or {"InputSource","InputSource1","InputSource2","InputSource3","InputSource4","WaterSource"}
    for _,f in ipairs(fields) do
      local parent=add(get(o,f),false,drainOnly)
      if parent and parent~=key then
        local links=drainOnly and n.drain or n.up
        links[#links+1]=parent
        n.edgeLabels[parent]=f
      end
    end
    local drain=add(get(o,"DrainSource"),false,true)
    if drain and drain~=key then n.drain[#n.drain+1]=drain end
    if rack and #n.up==0 then
      local parent=add(get(rt,"CoolingRoot"),false)
      if parent and parent~=key then n.up[1]=parent end
    end
    return key
  end
  for _,o in ipairs(DCT.find_all("DCTServerRack")) do add(o,true) end
  for _,o in ipairs(DCT.find_all("DCTCoolantDistributionUnit")) do add(o,false) end
  return nodes,graph.build(nodes),alerts
end

local function lines(nodes,rows,alerts)
  local out={"Cooling systems","Stage draw / supplied / capacity (kW). ? = not exposed.",
    "Downstream rack draw is reported separately; shared racks are counted once per branch.",""}
  local printing,shown={},{}
  local drainNodes={}
  local function markDrain(key)
    if drainNodes[key] or not nodes[key] then return end
    drainNodes[key]=true
    for _,v in ipairs(nodes[key].drain) do markDrain(v) end
  end
  local function walk(key,depth)
    if #out>=150 then return end
    local n,r=nodes[key],rows[key]
    local indent=string.rep("  ",math.min(8,depth))
    if printing[key] then out[#out+1]=indent.."Loop link: "..n.name;return end
    if shown[key] then out[#out+1]=indent.."Shared branch: "..n.name;return end
    shown[key],printing[key]=true,true
    local s=indent..n.name.."  |  "..fmt(r.demand).." / "..fmt(r.supply).." / "..fmt(r.capacity).." kW"
    if not n.rack then s=s.."  ["..r.rackCount.." racks, "..fmt(r.downstreamDraw).." kW known draw"..(r.unknownDraw>0 and ", "..r.unknownDraw.." unknown" or "").."]" end
    if r.shortage and r.shortage>0 then s=s.."  SHORT "..fmt(r.shortage).." kW" end
    out[#out+1]=s
    if n.waterMain then out[#out+1]=indent.."  Water mains | pressure: "..fmt(n.pressure) end
    if n.cdu then
      local mains,partial=graph.endpoints(nodes,key,"up",function(x) return x.waterMain end)
      local ns={}
      for k in pairs(mains) do ns[#ns+1]=nodes[k].name end
      table.sort(ns)
      out[#out+1]=indent.."  Feed: "..(#ns>0 and table.concat(ns,", ") or "mains not resolved")..(partial and " (partial trace)" or "")
      out[#out+1]=indent.."  CDU: "..(n.working==nil and "unknown" or n.working and "working" or "inactive")
        .."  |  Problem: "..(n.problem or "?").."  |  Input quality: "..fmt(n.quality).."  |  Served: "..fmt(n.served)
    end
    if #n.drain>0 then
      local function route(k,path,seen)
        if #out>=145 then return end
        local d=nodes[k]
        if not d or seen[k] then out[#out+1]=indent.."  Drain: "..path.." -> unresolved or loop";return end
        markDrain(k)
        seen[k]=true
        path=path.." -> "..d.name
        if d.sewer or #d.drain==0 then
          out[#out+1]=indent.."  Drain: "..path..(d.sewer and " (outlet)" or " (end not verified)")
          for _,a in ipairs(alerts[k] or {}) do out[#out+1]=indent.."    ! "..a end
        else
          for _,nextId in ipairs(d.drain) do route(nextId,path,seen) end
        end
        seen[k]=nil
      end
      for _,d in ipairs(n.drain) do route(d,n.name,{[key]=true}) end
    end
    for _,a in ipairs(alerts[key] or {}) do out[#out+1]=indent.."  ! "..a end
    table.sort(r.children,function(a,b) return nodes[a].name<nodes[b].name end)
    for _,child in ipairs(r.children) do walk(child,depth+1) end
    printing[key]=nil
  end
  local roots={}
  for _,n in pairs(nodes) do for _,d in ipairs(n.drain) do markDrain(d) end end
  for k,n in pairs(nodes) do if #n.up==0 and (not drainNodes[k] or n.rack or n.waterMain) then roots[#roots+1]=k end end
  table.sort(roots,function(a,b) return nodes[a].name<nodes[b].name end)
  for _,k in ipairs(roots) do walk(k,0) end
  for k in pairs(nodes) do if not shown[k] and not drainNodes[k] then walk(k,0) end end
  if #out==4 then out[#out+1]="No cooling devices or racks visible in this save." end
  if #out>=150 then out[#out+1]="Display limit reached." end
  return table.concat(out,"\n")
end

DCT.key("F4",{"CONTROL"},function()
  local nodes,rows,alerts=snapshot()
  DCT.log("%s",lines(nodes,rows,alerts))
  if max_fault_toasts == 0 then return end
  local count=0
  for key,n in pairs(nodes) do
    if n.cdu and (n.working==false or alerts[key]) and count<max_fault_toasts then
      local text=n.name..": "..((alerts[key] or {})[1] or n.problem or "inactive: no reason exposed")
      count=count+1
      DCT.after(350*count,function() notify(text) end)
    end
  end
  if count==0 then notify("No active CDU fault reported. Full system trace in UE4SS.log.") end
end)

if cfg.show_tab_panel ~= false then
  require("company_panel").start({
    title="Cooling diagnostics", top=68, refresh=panel_refresh_ms,
    render=function() return lines(snapshot()) end,
  })
end
