local fault=require("fault")
local function kw(x)
  return type(x)=="number" and x>=0 and x<math.huge and ("%.1f"):format(x) or ""
end
local function row(style,depth,...)
  return {style=style,depth=depth,cells={...}}
end
local function add(list,style,depth,...)
  local item=row(style,depth,...)
  list[#list+1]=item
  return item
end
local function status(n,r)
  return fault(n,r) or n.condition or (n.working==true and "Working" or "")
end

return function(nodes,rows,alerts,groups,step)
  local view={supply={},drain={},index={}}
  local count,faults,used,numbers=0,0,{},{}
  local names={}
  for id,n in pairs(nodes) do
    if n.rack then count=count+1 end
    if not n.drainOnly and fault(n,rows[id]) then faults=faults+1 end
    names[n.name]=(names[n.name] or 0)+1
  end
  local function label(id)
    local name=nodes[id].name
    if names[name]==1 then return name end
    if not used[id] then
      numbers[name]=(numbers[name] or 0)+1
      used[id]=name.." "..numbers[name]
    end
    return used[id]
  end
  view.summary=("%d racks     %d measured faults"):format(count,faults)
  if #groups==0 then
    add(view.supply,"section",0,"No cooling equipment installed")
    add(view.supply,"detail",0,"Connect a rack to a cooling source to see its supply line.")
  else
    add(view.supply,"section",0,view.summary)
    add(view.supply,"heading",0,"Supply line","Racks","Rack kW","Delivered kW","Condition")
  end
  for _,line in ipairs(groups) do
    local seen,details={},{}
    local demand,supply,known,delivered=0,0,0,0
    local firstIssue,unknown,warning
    local function walk(id,depth,first)
      if seen[id] then return end
      seen[id]=true
      step()
      local n,r=nodes[id],rows[id]
      if #n.up>1 then
        first=nil
        local feeds={}
        for _,key in ipairs(n.up) do feeds[#feeds+1]=label(key) end
        add(details,"detail",depth,"Feeds from "..table.concat(feeds,", "))
      end
      local issue=fault(n,r)
      if alerts[id] then warning=warning or "Check alerts" end
      local state=status(n,r)
      if issue and not first then
        first=label(id)
        firstIssue=firstIssue or first.."  "..issue
        state="First fault: "..issue
      elseif n.condition=="Warning" or n.condition=="Starting" then
        warning=warning or n.condition
      end
      if #n.up==0 and not n.waterMain and not n.air then
        unknown=true
        add(details,"detail",depth,"Upstream link unknown")
      end
      if r.cycle then unknown=true; add(details,"detail",depth,"Loop in supply route") end
      if n.rack then
        if r.demand then demand=demand+r.demand; known=known+1 end
        if r.supply then supply=supply+r.supply; delivered=delivered+1 end
        if first and first~=label(id) then state=(issue or "Affected").." via "..first end
      elseif r.rackCount>0 then
        state=(state~="" and state.."  /  " or "")..r.rackCount.." racks"
      end
      if not n.inlet or issue then
        add(details,issue and "fault" or n.rack and "rack" or "stage",depth,
          label(id),kw(r.demand),kw(r.supply),kw(r.capacity),state)
      end
      if kw(n.effective)~="" then add(details,"detail",depth,"Effective capacity "..kw(n.effective).." kW") end
      if kw(n.pressure)~="" then add(details,"detail",depth,"Water pressure "..kw(n.pressure)) end
      for _,alert in ipairs(alerts[id] or {}) do add(details,"fault",depth,alert) end
      for _,child in ipairs(r.children) do walk(child,depth+(#r.children>1 and 1 or 0),first) end
    end
    for _,id in ipairs(line.roots) do walk(id,0) end
    for _,id in ipairs(line.ids) do walk(id,0) end
    local total=#line.racks
    local root=line.key
    local prefix=line.water and "Water" or line.air and "Air" or "Cooling"
    local title=prefix.."  /  "..label(root)
    if total==0 then title="No racks  /  "..label(root)
    elseif nodes[root].rack then title="No verified feed  /  "..label(root) end
    local function sum(value,num)
      return num==0 and "" or kw(value)..(num<total and " known" or "")
    end
    local state=firstIssue or warning or (unknown and "Route unknown" or "No measured fault")
    local item=add(view.supply,firstIssue and "fault" or "stage",0,title,tostring(total),
      sum(demand,known),sum(supply,delivered),state)
    view.index[root]=#view.supply
    item.key,item.details=root,details
    table.insert(details,1,row("heading",0,"Equipment","Demand kW","Delivered kW","Capacity kW","Condition"))
  end
  local drain,connected={},{}
  for _,n in pairs(nodes) do
    for _,target in ipairs(n.drain) do connected[target]=true end
  end
  for id,n in pairs(nodes) do
    if connected[id] or (n.drainOnly and not n.inlet and not n.sewer) or #n.drain>0 or n.requiresDrain then
      drain[#drain+1]=id
    end
  end
  table.sort(drain)
  if #drain>0 then
    add(view.drain,"section",0,"Drain connections")
    add(view.drain,"heading",0,"Equipment","In use","Ports","Pressure","Drains to")
    for _,id in ipairs(drain) do
      step()
      local n=nodes[id]
      local links={}
      for _,target in ipairs(n.drain) do links[#links+1]=label(target) end
      local issue=n.drainOnly and fault(n,rows[id]) or n.requiresDrain and #links==0 and "Drain required"
      local outlet=n.sewer and "Sewer" or #links>0 and table.concat(links,", ") or "Unknown"
      add(view.drain,issue and "fault" or "stage",0,label(id),tostring(n.ports or ""),
        tostring(n.limit or ""),kw(n.pressure),issue or outlet)
    end
  end
  return view
end
