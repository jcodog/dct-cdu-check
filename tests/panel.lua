local timers, nodes = {}, {}
local methods = {}
function methods:IsValid() return true end
function methods:IsA(c) return self.kind == c.kind end
function methods:IsHovered() return self.hovered == true end
function methods:SetVisibility(v) self.visibility=v end
function methods:SetText(v) self.text=type(v)=="table" and v:ToString() or v end
function methods:SetContent(v) self.content=v; return self end
function methods:GetParent() return self.parent end
function methods:SetSelected(v) self.selected=v end
function methods:IsSelected() return self.selected end
function methods:SetRenderOpacity(v) self.opacity=v end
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
function methods:SetColorAndOpacity(v) self.tint=v.SpecifiedColor end
local function object(kind)
  local o=setmetatable({kind=kind,children={},Font={}}, {__index=methods})
  nodes[#nodes+1]=o
  return o
end
local stockFont=object("IconFont")
utf8=utf8 or {char=function(code) return tostring(code) end}
function StaticFindObject(path)
  local x=object(path:match("[^.]+$"))
  function x:Len() return 1 end
  return x
end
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
local stock=object("StockItem")
stock.Button=object("Button")
stock.Button.selected=true
stock.SelectedBar=object("SelectedBar")
stock.IconGlyph=object("TextBlock")
stock.IconGlyph.Font={FontObject=stockFont,Size=16}
stock.IconGlyph.parent=object("SizeBox")
stock.IconGlyph.parent.WidthOverride=20
stock.LabelText=object("TextBlock")
root.Rail.Items={ForEach=function(_,fn) fn(1,{get=function() return stock end}) end}
root.Header=object("DCTPageHeader")
root.Header.TitleText=object("TextBlock")
root.Header.TitleText.text="Build"
root.Header.SubtitleText=object("TextBlock")
root.Header.SubtitleText.text="Build subtitle"
root.Header.ActionStack=object("HorizontalBox")
root.Header.ActionStack.visibility=0
root.Pages=object("WidgetSwitcher")
local build=object("Build")
root.Pages:add(build)
root.Pages.active=build
local module=dofile(arg[1].."/company_panel.lua")
local actions=0
local timerState=coroutine.running()
local function engineRead()
  assert(coroutine.running()==timerState,"UE4SS rejected unregistered Lua state")
end
local function startAI()
  module.start({order=2,title="AI Token Diagnostics",glyph=0xE322,subtitle="Credits",first="Diagnostics",second="Trace",refresh=1500,
    action=function() actions=actions+1 end,
    render=function() engineRead(); return {supply={{cells={"Company production"}}}} end})
end
local function startCooling()
  module.start({order=1,title="Cooling",subtitle="Lines",glyph=0xEB3B,first="Cooling",second="Drainage",refresh=1200,render=function()
    engineRead()
    renders=renders+1
    local supply={}
    for i=1,100 do supply[i]={cells={"Rack "..i,tostring(renders),"10","not exposed",""}} end
    supply[1].key="s1"
    supply[1].details={{cells={"Branch 1"}}}
    return function()
      engineRead()
      return {supply=supply,index={s1=1},drain={{cells={"Sewer"}}}}
    end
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
local icon=tab.content.children[1].content
local chip=ai.content.children[1].content
assert(icon.text==utf8.char(0xEB3B) and chip.text==utf8.char(0xE322))
assert(icon.Font.FontObject==stockFont and chip.Font.Size==16)
local plain=icon.tint
tab.hovered=true;tick(5)
assert(icon.tint~=plain and icon.tint==tab.content.children[2].tint)
tab.hovered=false
local attempts=0
module.start({order=0,title="Late",refresh=1200,first="Late",second="Late",render=function()
  attempts=attempts+1
  if attempts<3 then error("Unregistered state 0x"..attempts) end
  return {supply={{cells={"Recovered"}}}}
end})
assert(page and mounts==1 and #root.children==0 and root.Pages.active==build)
local function firstCell() return root.Pages.active.children[2].children[1].content.active.children[1].text end
local title,subtitle=root.Header.TitleText,root.Header.SubtitleText
press(tab)
assert(root.Header.TitleText~=title and root.Header.SubtitleText~=subtitle)
root.Header.TitleText:SetText("Build")
root.Header.SubtitleText:SetText("Build subtitle")
assert(root.Pages.active==page and renders==1 and title.text=="Cooling")
assert(stock.Button.selected==false and stock.SelectedBar.opacity==0)
assert(subtitle.text=="Lines" and icon.tint.G==.56)
assert(#page.children[2].children<=5)
tick(16)
assert(#page.children[2].children==14)
local toolbar=page.children[1].children
press(toolbar[5]); assert(firstCell()=="Rack 15")
press(toolbar[2]); assert(firstCell()=="Sewer")
press(toolbar[1]); assert(firstCell()=="+   Rack 1" and renders==1)
local line=page.children[2].children[1]
local beforeExpand=renders
press(line)
assert(firstCell()=="-   Rack 1" and renders==beforeExpand)
press(line)
assert(firstCell()=="+   Rack 1" and renders==beforeExpand)
local created=#nodes
tick(48)
assert(#nodes==created and renders==2,"refresh must reuse the cells")
local aiPage=root.Pages.children[3]
assert(aiPage and aiPage~=page and #sidebar.children==3)
assert(#aiPage.children==0,"hidden page must stay lazy")
assert(toolbar[1].content.text=="Cooling" and toolbar[2].content.text=="Drainage")

press(toolbar[2])
press(ai); tick(2)
local aiToolbar=aiPage.children[1].children
assert(aiToolbar[1].content.text=="Diagnostics")
assert(root.Pages.active==aiPage and firstCell()=="Company production")
assert(title.text=="AI Token Diagnostics" and chip.tint.G==.56 and icon.tint.G~=.56)
press(aiToolbar[2]); assert(actions==1)
press(tab)
assert(root.Pages.active==page and firstCell()=="Sewer","restore the independent drainage view")
press(toolbar[1]); press(toolbar[5])
press(ai); press(tab)
assert(firstCell()=="Rack 15","restore the independent cooling page number")
press(root.Rail)
assert(root.Header.TitleText==title and root.Header.SubtitleText==subtitle)
assert(root.Pages.active==build and root.Header.TitleText.text=="Build")
assert(root.Header.ActionStack.visibility==0)
assert(root.Header.SubtitleText.text=="Build subtitle" and stock.Button.selected and stock.SelectedBar.opacity==1)
local stable=#nodes
local scans=renders
press(tab)
local warm=renders
open=false;tick()
for i=1,100 do tick() end
assert(warm==renders and renders<=scans+1)
open=true;tick(5)
for i=1,12 do
  press(tab)
  open=false;tick()
  open=true;tick(5)
  assert(#nodes==stable and #root.Rail.ItemBox.children==1 and #root.Pages.children==3)
end
press(tab)
open=false; tick(); assert(root.Pages.active==build)
local before=renders
tick(100); assert(renders==before)
open=true; tick(5); assert(mounts==1 and #root.Pages.children==3)
reset(); tick(5); assert(#root.Rail.ItemBox.children==1 and #root.Pages.children==4)
local errors={}
DCT.warn=function(fmt,msg) errors[#errors+1]=msg end
local late=root.Rail.ItemBox.children[1].children[2].content
press(late)
tick(120)
local retry=root.Pages.active.children[1].children
assert(attempts==1 and retry[3].text:find("Load failed"),"failed scan must not loop")
press(retry[1])
assert(attempts==2 and #errors==1,"changing addresses must not spam the log")
press(retry[1])
assert(firstCell()=="Recovered" and retry[3].text=="","manual retry must clear failure")
print("Separate pages, stock glyph slots, late registration, expansion, 12 reopen cycles, one timer and hidden idle passed.")
