local M={}
local function get(f)
  local ok,value=pcall(f)
  if ok then return value end
end
local function valid(w) return w and get(function() return w:IsValid() end)==true end
local function same(a,b)
  return a==b or (valid(a) and valid(b) and a:GetAddress()==b:GetAddress())
end
local function company(helpers)
  local pc=helpers and get(helpers.GetPlayerController)
  if not valid(pc) then
    pc=DCT.player()
    if not valid(pc) or not get(function() return pc:IsLocalController() end) then return end
  end
  local hud=get(function() return pc:GetHUD() end)
  if not valid(hud) then hud=get(function() return pc.MyHUD end) end
  if not valid(hud) then return end
  local menu=hud.CompanyMenuWidget
  if not valid(menu) then return end
  local open=get(function() return hud:IsCompanyMenuOpen() end)
  if open or (open==nil and menu:IsVisible()) then return menu end
end

-- Search only the local Company tree. Agent Ops uses the same frame class.
local function frame(menu)
  local queue,seen={menu},{}
  for i=1,180 do
    local w=queue[i]
    if not w then break end
    if valid(w) and not seen[w:GetAddress()] then
      seen[w:GetAddress()]=true
      if get(function() return valid(w.Rail) and valid(w.Rail.ItemBox) and valid(w.Pages) end) then return w end
      local root=get(function() return w.WidgetTree.RootWidget end)
      if valid(root) then queue[#queue+1]=root end
      for j=0,(get(function() return w:GetChildrenCount() end) or 0)-1 do
        queue[#queue+1]=w:GetChildAt(j)
      end
    end
  end
end

local function color(r,g,b) return {R=r,G=g,B=b,A=1} end
local ink=color(.88,.92,1)
local muted=color(.43,.53,.69)
local blue=color(.048,.45,.88)
local gold=color(1,.56,.035)
local red=color(1,.29,.22)
local navy=color(.002,.006,.018)
local active=color(.004,.033,.105)
local surface=color(.006,.016,.041)
local function pad(x,y) return {Left=x,Right=x,Top=y,Bottom=y} end
local function tint(w,c) w:SetColorAndOpacity({SpecifiedColor=c,ColorUseRule=0}) end
local function mount(menu,f)
  local tree=menu.WidgetTree
  local font=StaticFindObject("/Game/DCT/UI/Fonts/F_DCT_UI.F_DCT_UI")
  local function new(kind)
    local w=StaticConstructObject(StaticFindObject("/Script/UMG."..kind),tree)
    assert(valid(w),"Cannot create "..kind)
    return w
  end
  local function text(value,size,c,bold)
    local w=new("TextBlock")
    if valid(font) then
      w.Font.FontObject=font
      w.Font.TypefaceFontName=FName(bold and "SemiBold" or "Regular")
    end
    w.Font.Size=size
    w:SetText(FText(value))
    tint(w,c)
    w:SetVisibility(3)
    return w
  end
  local function box(content,bg,padding)
    local w=new("Border")
    w:SetBrushColor(bg)
    w:SetPadding(padding)
    w:SetContent(content)
    return w
  end
  local function control(label,side)
    local caption=text(label,15,muted,true)
    local w=box(caption,side and navy or surface,side and {Left=45,Top=10,Bottom=10,Right=8} or pad(18,8))
    w:SetVisibility(0)
    return {widget=w,caption=caption,side=side}
  end
  local sidebar=new("VerticalBox")
  sidebar:AddChildToVerticalBox(text("SYSTEMS",13,muted,true)):SetPadding(pad(12,10))
  local tab=control("Cooling",true)
  local accent=box(tab.widget,navy,{Left=3,Top=0,Right=0,Bottom=0})
  tab.accent=accent
  sidebar:AddChildToVerticalBox(accent)
  local page=new("VerticalBox")
  local toolbar=new("HorizontalBox")
  local supply,drain=control("Cooling"),control("Drainage")
  toolbar:AddChildToHorizontalBox(supply.widget):SetPadding({Right=8})
  toolbar:AddChildToHorizontalBox(drain.widget)
  page:AddChildToVerticalBox(toolbar):SetPadding(pad(32,16))
  local scroll=new("ScrollBox")
  local slot=page:AddChildToVerticalBox(scroll)
  slot:SetSize({SizeRule=1,Value=1})
  slot:SetPadding({Left=32,Right=24,Top=0,Bottom=20})
  local rows={}
  local function update(data)
    local widths={.36,.145,.145,.145,.205}
    for i,row in ipairs(data) do
      local old=rows[i]
      local key=table.concat(row.cells,"\n")..(row.style or "")..row.depth
      if not old then
        old={widget=new("Border")}
        scroll:AddChild(old.widget)
        rows[i]=old
      end
      if old.key~=key then
        local kind=row.style
        local line=new("HorizontalBox")
        local heading=kind=="heading" or kind=="section"
        local fg=kind=="fault" and red or kind=="section" and blue or
          (kind=="rack" or kind=="detail" or kind=="heading") and muted or ink
        for j,value in ipairs(row.cells) do
          local cell=text(value:gsub("^%s+",""),kind=="section" and 16 or 13,fg,heading or kind=="stage")
          cell:SetAutoWrapText(true)
          local s=line:AddChildToHorizontalBox(cell)
          s:SetSize({SizeRule=1,Value=#row.cells==1 and 1 or widths[j]})
          s:SetPadding({Left=j==1 and math.min(row.depth,10)*18 or 0,Right=8,Top=0,Bottom=0})
        end
        old.widget:SetBrushColor(kind=="heading" and active or kind=="stage" and surface or navy)
        old.widget:SetPadding(pad(14,kind=="detail" and 3 or 8))
        old.widget:SetContent(line)
        old.key=key
      end
    end
    for i=#rows,#data+1,-1 do rows[i].widget:RemoveFromParent(); rows[i]=nil end
  end
  local pages=f.Pages
  local ok,err=pcall(function()
    pages:AddChild(page)
    assert(pages:GetChildIndex(page)>=0,"Company page rejected")
    f.Rail.ItemBox:AddChild(sidebar)
    assert(f.Rail.ItemBox:GetChildIndex(sidebar)>=0,"Company navigation rejected")
  end)
  if not ok then sidebar:RemoveFromParent(); page:RemoveFromParent(); error(err) end
  return {menu=menu,rail=f.Rail,header=f.Header,pages=pages,page=page,sidebar=sidebar,
    tab=tab,supply=supply,drain=drain,scroll=scroll,update=update,section="supply"}
end

local function paint(control,selected)
  local hover=control.widget:IsHovered()
  local state=selected and 2 or hover and 1 or 0
  if control.state==state then return end
  control.state=state
  control.widget:SetBrushColor(state>0 and active or control.side and navy or surface)
  if control.accent then control.accent:SetBrushColor(selected and blue or navy) end
  tint(control.caption,selected and gold or hover and ink or muted)
end
local function close(s)
  if not s.open then return end
  s.open=false
  if valid(s.pages) and same(s.pages:GetActiveWidget(),s.page) and valid(s.previous) then
    s.pages:SetActiveWidget(s.previous)
  end
  if valid(s.title) and s.title:GetText():ToString()=="Cooling" then s.title:SetText(FText(s.oldTitle)) end
  for _,part in ipairs(s.hidden) do
    if valid(part.widget) then part.widget:SetVisibility(part.visibility) end
  end
  s.hidden={}
end
local function open(s)
  s.previous=s.pages:GetActiveWidget()
  s.hidden={}
  s.open=true
  s.elapsed=math.huge
  s.pages:SetActiveWidget(s.page)
  if valid(s.header) then
    s.title=s.header.TitleText
    if valid(s.title) then
      s.oldTitle=s.title:GetText():ToString()
      s.title:SetText(FText("Cooling"))
    end
    for _,field in ipairs({"ActionStack","SubtitleText","TileBox"}) do
      local part=s.header[field]
      if valid(part) then
        s.hidden[#s.hidden+1]={widget=part,visibility=part:GetVisibility()}
        part:SetVisibility(1)
      end
    end
  end
end
function M.start(options)
  local helpers=get(function() return require("UEHelpers") end)
  local s,wait,warned=nil,0,false
  local function reset()
    if s then
      get(function() close(s) end)
      get(function() s.sidebar:RemoveFromParent() end)
      get(function() s.page:RemoveFromParent() end)
    end
    s,wait,warned=nil,0,false
  end
  DCT.on("map_loaded",reset)
  DCT.key("LEFT_MOUSE_BUTTON",function()
    if not s or not same(company(helpers),s.menu) then return end
    if s.tab.widget:IsHovered() then
      if s.open then close(s) else open(s) end
    elseif s.open and (s.supply.widget:IsHovered() or s.drain.widget:IsHovered()) then
      s.section=s.drain.widget:IsHovered() and "drain" or "supply"
      s.scroll:ScrollToStart()
      s.elapsed=math.huge
    elseif s.open and s.rail:IsHovered() then close(s) end
  end)
  local function tick()
    local menu=company(helpers)
    if not menu then if s then close(s) end; return end
    if s and (not same(menu,s.menu) or not valid(s.page) or not valid(s.sidebar)) then reset() end
    if not s then
      if wait>0 then wait=wait-1; return end
      wait=20
      local f=assert(frame(menu),"Company rail or page switcher unavailable")
      s=mount(menu,f)
      DCT.log("Cooling mounted in Company / Systems")
    end
    if s.open and not same(s.pages:GetActiveWidget(),s.page) then close(s) end
    paint(s.tab,s.open)
    if not s.open then return end
    paint(s.supply,s.section=="supply")
    paint(s.drain,s.section=="drain")
    s.elapsed=s.elapsed+50
    if s.elapsed>=options.refresh then
      s.elapsed=0
      s.update(options.render()[s.section])
    end
  end
  DCT.every(50,function()
    local ok,err=pcall(tick)
    if not ok and not warned then
      DCT.warn("Cooling page: %s. Ctrl+F4 remains available.",tostring(err))
      warned=true
    end
  end)
end
return M
