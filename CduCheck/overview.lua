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
  local function put(line) out[#out+1]=line end
  local function byName(a,b) return nodes[a].name<nodes[b].name end
  local function names(list)
    local result={}
    for _,id in ipairs(list) do result[#result+1]=nodes[id].name end
    table.sort(result)
    return table.concat(result,", ")
  end
  local count, faults=0,0
  for id,n in pairs(nodes) do
    if n.rack then count=count+1 end
    if fault(n,rows[id]) then faults=faults+1 end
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
  put(("%d racks  |  %d short or offline stages (including racks)"):format(count,faults))
  put("Cooling kW     demand / delivered / capacity")
  put("First fault follows the feed from mains to racks.")
  local function details(id,pad)
    local n=nodes[id]
    if n.water then
      put(pad.."Water flow "..reading(n.flow).."  |  pressure "..reading(n.pressure))
    end
    if n.cdu then
      put(pad.."Problem "..(n.problem or "not exposed").."  |  quality "..reading(n.quality).."  |  served "..reading(n.served))
    end
    for _,a in ipairs(alerts[id] or {}) do put(pad.."! "..a) end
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
    if issue then
      line=line..(first and "  " or "  FIRST FAULT  ")..issue
      first=first or n.name
    end
    if n.rack and first and first~=n.name then line=line.."  |  affected via "..first end
    if n.rack or r.demand or r.supply or r.capacity or not n.water then
      line=line.."   "..reading(r.demand).." / "..reading(r.supply).." / "..reading(r.capacity)
    end
    put(line)
    if n.effective then put(pad.."   Effective capacity "..reading(n.effective).." kW") end
    if r.cycle then put(pad.."   Cycle in supply links") end
    details(id,pad.."   ")
    for _,child in ipairs(r.children) do walk(child,depth+1,first) end
  end
  table.sort(roots,byName)
  local function system(id)
    local r=rows[id]
    put("")
    put((nodes[id].waterMain and "Mains" or "Upstream link not exposed")..
      "  |  known rack demand "..reading(r.downstreamDraw).." kW"..
      (r.unknownDraw>0 and "  |  "..r.unknownDraw.." unknown" or ""))
    walk(id,0)
  end
  for _,id in ipairs(roots) do system(id) end
  for _,id in ipairs(other) do shown[id]=true end
  for id,n in pairs(nodes) do if not shown[id] and not n.drainOnly then system(id) end end
  if #other>0 then put("\nZero demand, no exposed feed  |  "..names(other)) end

  put("\nDrain")
  local inputs={}
  for id,n in pairs(nodes) do
    for _,target in ipairs(n.drain) do
      inputs[target]=inputs[target] or {}
      inputs[target][#inputs[target]+1]=id
    end
  end
  if #drains==0 then put("Drain route not exposed") end
  table.sort(drains,byName)
  for _,id in ipairs(drains) do
    local n=nodes[id]
    put(n.name..(n.sewer and " (outlet)" or #n.drain==0 and " (outlet not exposed)" or "")..
      (fault(n,rows[id]) and "  OFFLINE" or ""))
    put("   From "..names(inputs[id] or {}))
    details(id,"   ")
  end
  return table.concat(out,"\n")
end
