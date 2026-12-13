local function reading(value)
  if type(value)~="number" or value~=value or value<0 or value==math.huge then return "not exposed" end
  return string.format("%.1f",value)
end

local function fault(n,row)
  if n.working==false or n.condition=="Offline" then return "OFFLINE" end
  if row.shortage and row.shortage>0.001 then return "SHORT "..reading(row.shortage).." kW" end
end

return function(nodes,rows,alerts)
  local out, drains, roots, other, shown = {}, {}, {}, {}, {}
  local view={supply={},drain={}}
  local current=view.supply
  local function put(line,cells,style,depth)
    out[#out+1]=line
    if line~="" then current[#current+1]={cells=cells or {line},style=style,depth=depth or 0} end
  end
  local function byName(a,b) return nodes[a].name<nodes[b].name end
  local function names(list)
    local result={}
    for _,id in ipairs(list) do result[#result+1]=nodes[id].name end
    table.sort(result)
    return table.concat(result,", ")
  end
  local count, faults, drainFaults=0,0,0
  for id,n in pairs(nodes) do
    if n.rack then count=count+1 end
    if fault(n,rows[id]) then
      if n.drainOnly then drainFaults=drainFaults+1 else faults=faults+1 end
    end
    if n.drainOnly then
      drains[#drains+1]=id
    elseif #n.up==0 then
      if n.rack and rows[id].demand==0 and not alerts[id] then
        other[#other+1]=id
      else
        roots[#roots+1]=id
      end
    end
  end
  view.summary=("%d racks    /    %d measured faults"):format(count,faults)
  put(view.summary,nil,"section")
  put("Cooling kW     demand / delivered / capacity",{"Equipment","Demand (kW)","Delivered (kW)","Capacity (kW)","Status"},"heading")
  local function details(id,pad,depth)
    local n=nodes[id]
    if n.water then
      if type(n.flow)=="number" or type(n.pressure)=="number" then
        put(pad.."Water flow "..reading(n.flow).."  |  pressure "..reading(n.pressure),nil,"detail",depth)
      else
        put(pad.."Water flow and pressure not exposed",nil,"detail",depth)
      end
    end
    if n.cdu then
      put(pad.."Problem "..(n.problem or "not exposed").."  |  quality "..reading(n.quality).."  |  served "..reading(n.served))
    end
    for _,a in ipairs(alerts[id] or {}) do put(pad.."! "..a,nil,"fault",depth) end
  end
  local function walk(id,depth,first)
    local n,r=nodes[id],rows[id]
    local pad=string.rep("   ",depth)
    -- Multiple feeds can compensate for each other. Keep the evidence on
    -- each incoming leg and restart attribution at the junction.
    if #n.up>1 then first=nil end
    if shown[id] then
      put(pad.."See "..n.name..(first and "  |  affected via "..first or ""))
      return
    end
    shown[id]=true
    local issue=fault(n,r)
    local line=pad..n.name
    if #n.up>1 then put(pad.."Feeds from "..names(n.up)) end
    if not n.rack then line=line.."  ["..r.rackCount.." racks]" end
    local isFirst=issue and not first
    if issue then
      line=line..(first and "  " or "  FIRST FAULT  ")..issue
      first=first or n.name
    end
    if n.rack and first and first~=n.name then line=line.."  |  affected via "..first end
    if n.rack or r.demand or r.supply or r.capacity or not n.water then
      line=line.."   "..reading(r.demand).." / "..reading(r.supply).." / "..reading(r.capacity)
    end
    local status=issue or ""
    if isFirst then status="First fault  "..issue end
    if n.rack and first and first~=n.name then status=status.."  via "..first end
    if not n.rack and status=="" then status=r.rackCount.." racks" end
    local function metric(x)
      if n.water and not r.demand and not r.supply and not r.capacity then return "" end
      return reading(x)
    end
    put(line,{n.name,metric(r.demand),metric(r.supply),metric(r.capacity),status},
      issue and "fault" or n.rack and "rack" or "stage",depth)
    if n.effective then put(pad.."   Effective capacity "..reading(n.effective).." kW",nil,"detail",depth) end
    if r.cycle then put(pad.."   Cycle in supply links") end
    details(id,pad.."   ",depth)
    for _,child in ipairs(r.children) do walk(child,depth+1,first) end
  end
  table.sort(roots,byName)
  local function system(id)
    local r=rows[id]
    put("")
    put((nodes[id].waterMain and "Mains" or "Upstream link not exposed")..
      "  |  known rack demand "..reading(r.downstreamDraw).." kW"..
      (r.unknownDraw>0 and "  |  "..r.unknownDraw.." unknown" or ""),nil,"section")
    walk(id,0)
  end
  for _,id in ipairs(roots) do system(id) end
  for _,id in ipairs(other) do shown[id]=true end
  for id,n in pairs(nodes) do if not shown[id] and not n.drainOnly then system(id) end end
  if #other>0 then put("\nZero demand, no exposed feed  |  "..names(other)) end

  current=view.drain
  put("\nDrain  |  "..#drains.." devices  /  "..drainFaults.." offline",nil,"section")
  put("Drain routes",{"Drain route","Ports used","Total ports","Pressure","Outlet"},"heading")
  local inputs,visited={},{}
  for id,n in pairs(nodes) do
    for _,target in ipairs(n.drain) do
      inputs[target]=inputs[target] or {}
      inputs[target][#inputs[target]+1]=id
    end
  end
  if #drains==0 then put("Drain route not exposed") end
  local function trace(id,depth,path)
    local n=nodes[id]
    if path[id] then put("Loop at "..n.name,nil,"fault",depth); return end
    if visited[id] then put("Shared connection to "..n.name,nil,"detail",depth); return end
    visited[id],path[id]=true,true
    local outlet=n.sewer and "Sewer" or #n.drain>0 and names(n.drain) or "not exposed"
    local function ports(x) return type(x)=="number" and tostring(x) or "not exposed" end
    local issue=fault(n,rows[id])
    local line=string.rep("   ",depth)..n.name..(n.sewer and " (outlet)" or " -> "..outlet)
    put(line.."  ports "..ports(n.ports).."/"..ports(n.limit).."  pressure "..reading(n.pressure)..(issue and "  "..issue or ""),
      {n.name,ports(n.ports),ports(n.limit),reading(n.pressure),issue or outlet},
      issue and "fault" or "stage",depth)
    details(id,"   ",depth)
    local children=inputs[id] or {}
    table.sort(children,byName)
    for _,child in ipairs(children) do
      if nodes[child].drainOnly then trace(child,depth+1,path)
      else
        put(string.rep("   ",depth+1)..nodes[child].name.." -> "..n.name,
          {nodes[child].name,"","","",n.name},"rack",depth+1)
      end
    end
    path[id]=nil
  end
  table.sort(drains,byName)
  for _,id in ipairs(drains) do if nodes[id].sewer then trace(id,0,{}) end end
  for _,id in ipairs(drains) do if not visited[id] and #nodes[id].drain==0 then trace(id,0,{}) end end
  for _,id in ipairs(drains) do if not visited[id] then trace(id,0,{}) end end
  return table.concat(out,"\n"),view
end
