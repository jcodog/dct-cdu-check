local X={}
local function num(n)
  return type(n)=="number" and n==n and n>=0 and n<math.huge and n or nil
end
function X.build(nodes)
  local parents, rows = {}, {}
  for id,n in pairs(nodes) do
    local seen={}
    for _,up in ipairs(n.up or {}) do
      if nodes[up] and up~=id and not seen[up] then
        seen[up]=true
        parents[up]=parents[up] or {}
        parents[up][#parents[up]+1]=id
      end
    end
  end
  for id,n in pairs(nodes) do
    local seen, active, racks, unknown, draw, cycle = {},{},0,0,0,false
    local function visit(k)
      if active[k] then cycle=true;return end
      if seen[k] then return end
      seen[k],active[k]=true,true
      local row=nodes[k]
      if row.rack then
        racks=racks+1
        local kw=num(row.demand)
        if kw then draw=draw+kw else unknown=unknown+1 end
      end
      for _,child in ipairs(parents[k] or {}) do visit(child) end
      active[k]=nil
    end
    visit(id)
    local supply, demand, capacity=num(n.supply),num(n.demand),num(n.capacity)
    table.sort(parents[id] or {},function(a,b) return (nodes[a].name or a)<(nodes[b].name or b) end)
    rows[id]={rackCount=racks,unknownDraw=unknown,downstreamDraw=draw,cycle=cycle,
      demand=demand,supply=supply,capacity=capacity,children=parents[id] or {},
      shortage=demand and supply and math.max(0,demand-supply) or nil}
  end
  return rows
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
