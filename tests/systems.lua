local G=dofile("systems.lua")
local x={
  cryo={demand=150,supply=125,capacity=160},
  tanks1={up={"cryo"}},tanks2={up={"cryo"}},tanks3={up={"cryo"}},
  missing={rack=true,up={"tanks2"}},
}
for i=1,8 do x["r"..i]={rack=true,demand=10,supply=8,up={"tanks1"}} end
x.r1.up={"tanks1","tanks3"}
local o=G.build(x)
assert(o.cryo.rackCount==9 and o.cryo.downstreamDraw==80 and o.cryo.unknownDraw==1)
assert(o.tanks1.rackCount==8 and o.tanks3.rackCount==1)
assert(o.cryo.shortage==25 and o.r8.shortage==2)
assert(o.tanks2.shortage==nil)
x.cryo.up={"tanks1"}
assert(G.build(x).cryo.cycle)
print("Cooling topology tests passed: branching, shared rack deduplication, unknown readings, shortage, cycle.")

local pipes={rack={up={"tank"}},tank={up={"cryo"}},cryo={up={"filter","other"},drain={"pump"}},filter={up={"main"}},other={up={"main"}},main={waterMain=true},pump={drain={"sewer"}},sewer={sewer=true}}
local mains,partial=G.endpoints(pipes,"rack","up",function(n) return n.waterMain end)
assert(mains.main and not partial and next(mains,"main")==nil)
local drains,gap=G.endpoints(pipes,"cryo","drain",function(n) return n.sewer end)
assert(drains.sewer and not gap)
pipes.other.up={"other"}
mains,partial=G.endpoints(pipes,"rack","up",function(n) return n.waterMain end)
assert(mains.main and partial)
print("Whole-route tests passed: shared mains, separate sewer route, partial branch.")

local cache={}
local rows,groups=G.build(x,cache)
local original=cache.topology
x.r1.demand=25
rows=G.build(x,cache)
assert(cache.topology==original and rows.cryo.downstreamDraw==95)
x.r1.up={}
G.build(x,cache)
assert(cache.topology~=original)
print("Rack totals updated without rebuilding paths. Rewiring invalidated the topology.")
