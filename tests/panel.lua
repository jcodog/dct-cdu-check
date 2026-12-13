local timers, nodes = {}, {}
local methods = {}
function methods:IsValid() return true end
function methods:IsA(c) return self.kind == c.kind end
function methods:IsPressed() return self.pressed == true end
function methods:SetVisibility(v) self.visibility=v end
function methods:SetText(v) self.text=v end
function methods:SetContent(v) self.content=v end
function methods:add(v) self.children[#self.children+1]=v; return self end
methods.AddChildToVerticalBox=methods.add
methods.AddChild=methods.add
methods.AddChildToOverlay=methods.add
methods.AddChildToCanvas=methods.add
function methods:GetChildrenCount() return #self.children end
function methods:GetChildAt(i) return self.children[i+1] end
for _,m in ipairs({"SetBrushColor","SetPadding","SetWidthOverride","SetHeightOverride",
  "SetAutoWrapText","SetHorizontalAlignment","SetVerticalAlignment",
  "SetAutoSize","SetAnchors","SetAlignment","SetPosition","SetZOrder"}) do methods[m]=function() end end
local function object(kind)
  local o=setmetatable({kind=kind,children={}}, {__index=methods})
  nodes[#nodes+1]=o
  return o
end
function StaticFindObject(path) return object(path:match("[^.]+$")) end
function StaticConstructObject(c) return object(c.kind) end
FText=function(s) return s end
local open=false
local wrapper, root=object("Border"), object("Overlay")
wrapper:add(root)
local menu=object("Company")
menu.WidgetTree={RootWidget=wrapper}
function menu:IsVisible() return open end
local hud=object("HUD")
hud.CompanyMenuWidget=menu
local pc=object("LocalController")
pc.MyHUD=hud
local renders, actions, mounts=0,0,0
package.loaded.UEHelpers={GetPlayerController=function() return pc end}
DCT={
  player=function() error("do not use remote controller when local exists") end,
  on=function() end,
  log=function(message) if message:find("mounted",1,true) then mounts=mounts+1 end end,
  warn=function(fmt,...) error(fmt:format(...)) end,
  every=function(_, f) timers[#timers+1]=f end,
}
local module=dofile(arg[1].."/company_panel.lua")
module.start({title="Diagnostics",top=68,refresh=1200,action_label="Trace",
  action=function() actions=actions+1 end,render=function() renders=renders+1; return "Healthy loop" end})
local tick=timers[1]
tick()
assert(#root.children==0, "must not mount while closed")
open=true
tick()
assert(mounts==1 and #root.children==1, "visible menu mounts with no address or open API")
local col=root.children[1]
local toggle,body=col.children[1],col.children[2]
assert(body.visibility==2 and renders==0)
toggle.pressed=true
tick()
assert(body.visibility==0 and renders==1,"button opens report on a healthy system")
local action=body.content.children[2]
action.pressed=true
tick(); tick()
assert(actions==1,"one action per press")
open=false; tick()
assert(body.visibility==2)
open=true; toggle.pressed=false; tick()
assert(mounts==1 and #root.children==1,"reopening never adds a duplicate")
print("Panel mount, healthy report, action, close and re-open passed.")
