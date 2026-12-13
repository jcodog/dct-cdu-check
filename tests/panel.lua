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
DCT={
  player=function() error("do not use remote controller when local exists") end,
  on=function(_,fn) reset=fn end,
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
module.start({refresh=1200,render=function()
  renders=renders+1
  return {supply={{depth=0,cells={"Rack","10","10","not exposed",""}}},drain={{depth=0,cells={"Sewer"}}}}
end})
local tick=timers[1]
tick()
assert(#root.Rail.ItemBox.children==0)
open=true; tick()
local sidebar=root.Rail.ItemBox.children[1]
local tab=sidebar.children[2].content
local page=root.Pages.children[2]
assert(page and mounts==1 and #root.children==0 and root.Pages.active==build)
tab.hovered=true; click(); tick()
assert(root.Pages.active==page and renders==1 and root.Header.TitleText.text=="Cooling")
tab.hovered=false
local drainage=page.children[1].children[2]
drainage.hovered=true; click(); tick()
assert(page.children[2].children[1].content.children[1].text=="Sewer")
drainage.hovered=false
root.Rail.hovered=true; click(); tick()
assert(root.Pages.active==build and root.Header.TitleText.text=="Build")
assert(root.Header.ActionStack.visibility==0)
tab.hovered=true; click(); tick()
open=false; tick(); assert(root.Pages.active==build)
open=true; tick(); assert(mounts==1 and #root.Pages.children==2)
reset(); tick(); assert(#root.Rail.ItemBox.children==1 and #root.Pages.children==2)
print("Company rail, switching, drain tab, close, reopen and map reset passed.")
