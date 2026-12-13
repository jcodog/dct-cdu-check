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
methods.AddChildToHorizontalBox=methods.add
function methods:GetChildIndex(child)
  for i,v in ipairs(self.children) do if child==v then return i-1 end end
  return -1
end
function methods:GetAddress() return tostring(self) end
function methods:SetActiveWidget(w) self.active=w end
function methods:GetActiveWidget() return self.active end
function methods:GetVisibility() return self.visibility end
function methods:GetText() return {ToString=function() return self.text end} end
function methods:ScrollToStart() self.scrolled=true end
function methods:GetChildrenCount() return #self.children end
function methods:GetChildAt(i) return self.children[i+1] end
for _,m in ipairs({"SetColorAndOpacity","SetSize","SetBrushColor","SetPadding","SetWidthOverride","SetHeightOverride",
  "SetAutoWrapText","SetHorizontalAlignment","SetVerticalAlignment",
  "SetAutoSize","SetAnchors","SetAlignment","SetPosition","SetZOrder"}) do methods[m]=function() end end
local function object(kind)
  local o=setmetatable({kind=kind,children={},Font={}}, {__index=methods})
  nodes[#nodes+1]=o
  return o
end
function StaticFindObject(path) return object(path:match("[^.]+$")) end
function StaticConstructObject(c) return object(c.kind) end
FText=function(s) return s end
FName=FText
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
local events={}
DCT={
  player=function() error("do not use remote controller when local exists") end,
  on=function(name,fn) events[name]=fn; if name=="map_loaded" then reset=fn end end,
  emit=function(name,arg) if events[name] then events[name](arg); return 1 end; return 0 end,
  key=function(k,fn) assert(k=="LEFT_MOUSE_BUTTON");click=fn end,
  log=function(message) if message:find("mounted",1,true) then mounts=mounts+1 end end,
  warn=function(fmt,...) error(fmt:format(...)) end,
  every=function(_, f) timers[#timers+1]=f end,
}
root.Rail=object("DCTNavRail")
root.Rail.ItemBox=object("VerticalBox")
root.Header=object("DCTPageHeader")
root.Header.TitleText=object("TextBlock")
root.Header.TitleText.text="Build"
root.Header.ActionStack=object("HorizontalBox")
root.Header.ActionStack.visibility=0
root.Pages=object("WidgetSwitcher")
local build=object("Build")
root.Pages:add(build)
root.Pages.active=build
local module=dofile(arg[1].."/company_panel.lua")
local actions=0
local function startAI()
  module.start({order=2,title="AI Platform",first="Diagnostics",second="Trace",refresh=1500,
    action=function() actions=actions+1 end,
    render=function() return {supply={{cells={"Company production"}}}} end})
end
local function startCooling()
  module.start({order=1,title="Cooling",first="Cooling",second="Drainage",refresh=1200,render=function()
    renders=renders+1
    local supply={}
    for i=1,100 do supply[i]={cells={"Rack "..i,tostring(renders),"10","not exposed",""}} end
    return {supply=supply,drain={{cells={"Sewer"}}}}
  end})
end
if arg[1]=="PlatformProbe" then startAI(); startCooling() else startCooling(); startAI() end
assert(#timers==1)
local function tick(n) for i=1,n or 1 do timers[1]() end end
local function press(w) w.hovered=true; click(); w.hovered=false; tick(5) end
tick()
assert(#root.Rail.ItemBox.children==0)
open=true; tick(5)
local sidebar=root.Rail.ItemBox.children[1]
local tab,ai=sidebar.children[2].content,sidebar.children[3].content
local page=root.Pages.children[2]
assert(page and mounts==1 and #root.children==0 and root.Pages.active==build)
local function firstCell() return root.Pages.active.children[2].children[1].content.active.children[1].text end
press(tab)
assert(root.Pages.active==page and renders==1 and root.Header.TitleText.text=="Cooling")
assert(#page.children[2].children==14)
local toolbar=page.children[1].children
press(toolbar[5]); assert(firstCell()=="Rack 15")
press(toolbar[2]); assert(firstCell()=="Sewer")
press(toolbar[1]); assert(firstCell()=="Rack 1" and renders==1)
local created=#nodes
tick(48)
assert(#nodes==created and renders==2,"refresh must reuse the cells")
local aiPage=root.Pages.children[3]
assert(aiPage and aiPage~=page and #sidebar.children==3)
local aiToolbar=aiPage.children[1].children
assert(toolbar[1].content.text=="Cooling" and toolbar[2].content.text=="Drainage")
assert(aiToolbar[1].content.text=="Diagnostics")
press(toolbar[2])
press(ai)
assert(root.Pages.active==aiPage and firstCell()=="Company production")
assert(root.Header.TitleText.text=="AI Platform")
press(aiToolbar[2]); assert(actions==1)
press(tab)
assert(root.Pages.active==page and firstCell()=="Sewer","restore the independent drainage view")
press(toolbar[1]); press(toolbar[5])
press(ai); press(tab)
assert(firstCell()=="Rack 15","restore the independent cooling page number")
press(root.Rail)
assert(root.Pages.active==build and root.Header.TitleText.text=="Build")
assert(root.Header.ActionStack.visibility==0)
press(tab)
open=false; tick(); assert(root.Pages.active==build)
local before=renders
tick(100); assert(renders==before)
open=true; tick(5); assert(mounts==1 and #root.Pages.children==3)
reset(); tick(5); assert(#root.Rail.ItemBox.children==1 and #root.Pages.children==3)
print("Separate Systems pages: 1 timer, 14 of 100 rows, no extra navigation scans or widget allocation on refresh.")
