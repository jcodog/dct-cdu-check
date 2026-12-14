local X={}
local function num(n)
  return type(n)=="number" and n==n and n>=0 and n<math.huge and n or nil
end
-- Keep only IDs in the topology. Values and faults are sampled each refresh.
local function topology(nodes,step)
  local children, lines, visited, order = {}, {}, {}, {}
  for id,n in pairs(nodes) do
    local seen={}
    for _,up in ipairs(n.up or {}) do
      if nodes[up] and up~=id and not seen[up] then
        seen[up]=true
        children[up]=children[up] or {}
        table.insert(children[up],id)
      end
    end
    order[#order+1]=id
    step()
  end
  local function less(a,b)
    local x,y=nodes[a].name,nodes[b].name
    if x==y then return a<b end
    return x<y
  end
  table.sort(order,less)
  for _,ids in pairs(children) do table.sort(ids,less) end
  -- An inlet with no connected source or consumer is not a supply line.
  for _,id in ipairs(order) do
    if not visited[id] and not nodes[id].drainOnly then
      local line={ids={},roots={},racks={},key=id}
      local function join(k)
        local n=nodes[k]
        if visited[k] or not n or n.drainOnly then return end
        visited[k]=true
        step()
        table.insert(line.ids,k)
        if n.rack then table.insert(line.racks,k) end
        if n.water or n.cdu or n.liquid then line.water=true end
        if n.air or n.duct then line.air=true end
        if #(n.up or {})==0 then table.insert(line.roots,k) end
        for _,v in ipairs(children[k] or {}) do join(v) end
        for _,v in ipairs(n.up or {}) do join(v) end
      end
      join(id)
      if #line.ids>1 or not (nodes[id].inlet or nodes[id].waterMain) then
        table.sort(line.roots,less)
        line.key=line.roots[1] or id
        table.insert(lines,line)
      end
    end
  end
  local paths={}
  for _,id in ipairs(order) do
    local path={racks={},children=children[id] or {}}
    local seen,active={},{}
    local function visit(k)
      if active[k] then path.cycle=true; return end
      if seen[k] then return end
      seen[k],active[k]=true,true
      step()
      if nodes[k].rack then table.insert(path.racks,k) end
      for _,v in ipairs(children[k] or {}) do visit(v) end
      active[k]=nil
    end
    visit(id)
    paths[id]=path
  end
  return {paths=paths,lines=lines}
end

function X.build(nodes,cache,step)
  step=step or function() end
  local keys,changed={},not cache or not cache.topology
  for id,n in pairs(nodes) do
    local key=table.concat({n.class or "",n.name or "",table.concat(n.up or {},","),table.concat(n.drain or {},","),tostring(n.drainOnly),tostring(n.water)},"|")
    keys[id]=key
    if not changed and cache.keys[id]~=key then changed=true end
    step()
  end
  if not changed then
    for id in pairs(cache.keys) do if not keys[id] then changed=true; break end end
  end
  local t=changed and topology(nodes,step) or cache.topology
  if cache then cache.keys,cache.topology=keys,t end
  local rows={}
  for id,path in pairs(t.paths) do
    local n,draw,unknown=nodes[id],0,0
    for _,k in ipairs(path.racks) do
      local value=num(nodes[k].demand)
      if value then draw=draw+value else unknown=unknown+1 end
      step()
    end
    local demand,supply=num(n.demand),num(n.supply)
    rows[id]={rackCount=#path.racks,unknownDraw=unknown,downstreamDraw=draw,cycle=path.cycle,
      demand=demand,supply=supply,capacity=num(n.capacity),children=path.children,
      shortage=demand and supply and math.max(0,demand-supply) or nil}
  end
  return rows,t.lines
end
-- Returns each endpoint once, while marking dead ends and cycles as incomplete.
function X.endpoints(nodes, start, edge, terminal)
  local found, seen, active = {},{},{}
  local incomplete=false
  local function walk(k)
    local n=nodes[k]
    if not n or active[k] then incomplete=true; return end
    if seen[k] then return end
    seen[k],active[k]=true,true
    if terminal(n) then found[k]=true
    elseif #(n[edge] or {})==0 then incomplete=true
    else for _,up in ipairs(n[edge]) do walk(up) end end
    active[k]=nil
  end
  walk(start)
  return found,incomplete
end
return X
