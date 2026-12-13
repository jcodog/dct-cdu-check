local timers, nodes = {}, {}
local methods = {}
function methods:IsValid() return true end
function methods:IsA(c) return self.kind == c.kind end
function methods:IsHovered() return self.hovered == true end
function methods:SetVisibility(v) self.visibility=v end
function methods:SetText(v) self.text=v end
function methods:SetContent(v) self.content=v end
function methods:RemoveFromParent() table.remove(self.parent.children) end
function methods:add(v) v.parent=self; self.children[#self.children+1]=v; return self end
methods.AddChildToVerticalBox=methods.add
methods.AddChild=methods.add
methods.AddChildToOverlay=methods.add
methods.AddChildToCanvas=methods.add
function methods:GetChildrenCount() return #self.children end
function methods:GetChildAt(i) return self.children[i+1] end
for _,m in ipairs({"SetBackgroundColor","SetBrushColor","SetPadding","SetWidthOverride","SetHeightOverride",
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
local renders, mounts, click, reset=0,0
package.loaded.UEHelpers={GetPlayerController=function() return pc end}
DCT={
  player=function() error("do not use remote controller when local exists") end,
  on=function(_,fn) reset=fn end,
  key=function(k,fn) assert(k=="LEFT_MOUSE_BUTTON");click=fn end,
  log=function(message) if message:find("mounted",1,true) then mounts=mounts+1 end end,
  warn=function(fmt,...) error(fmt:format(...)) end,
  every=function(_, f) timers[#timers+1]=f end,
}
local module=dofile(arg[1].."/company_panel.lua")
module.start({title="Diagnostics",top=68,refresh=1200,
  render=function() renders=renders+1; return "Healthy loop" end})
local tick=timers[1]
tick()
assert(#root.children==0, "must not mount while closed")
open=true
tick()
assert(mounts==1 and #root.children==1, "visible menu mounts with no address or open API")
local col=root.children[1]
local toggle,body=col.children[1],col.children[2]
assert(body.visibility==2 and renders==0)
click(); tick(); assert(renders==0)
toggle.hovered=true
click(); tick()
assert(body.visibility==0 and renders==1)
click(); assert(body.visibility==2)
click(); open=false; tick(); assert(body.visibility==2)
open=true; tick(); assert(mounts==1 and #root.children==1)
reset(); tick(); assert(#root.children==1 and mounts==2)
print("Company panel click, close, reopen and map reset passed.")
