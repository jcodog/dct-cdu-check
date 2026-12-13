local M={}
local function get(f)
  local ok,value=pcall(f)
  if ok then return value end
end
local function valid(w) return w and get(function() return w:IsValid() end)==true end
local function same(a,b)
  return a==b or (valid(a) and valid(b) and a:GetAddress()==b:GetAddress())
end
local function localHud(helpers)
  local pc=helpers and get(helpers.GetPlayerController)
  if not valid(pc) then
    pc=DCT.player()
    if not valid(pc) or not get(function() return pc:IsLocalController() end) then return end
  end
  local hud=get(function() return pc:GetHUD() end)
  if not valid(hud) then hud=get(function() return pc.MyHUD end) end
  if not valid(hud) then return end
  return hud
end
local function company(hud)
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
local function mount(menu,f,options)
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
  local tabs={}
  for i,option in ipairs(options) do
    local tab=control(option.title,true)
    tab.accent=box(tab.widget,navy,{Left=3,Top=0,Right=0,Bottom=0})
    sidebar:AddChildToVerticalBox(tab.accent)
    tabs[i]=tab
  end
  local function makePage(option,index)
    local page=new("VerticalBox")
    local toolbar=new("HorizontalBox")
    local first,second,prev,nextPage=control(option.first),control(option.second),control("Previous"),control("Next")
    local position=text("",13,muted,false)
    local function tool(w)
      toolbar:AddChildToHorizontalBox(w):SetPadding(pad(4,0))
    end
    tool(first.widget)
    tool(second.widget)
    local spacer=toolbar:AddChildToHorizontalBox(position)
    spacer:SetSize({SizeRule=1,Value=1})
    spacer:SetPadding(pad(18,8))
    tool(prev.widget)
    tool(nextPage.widget)
    page:AddChildToVerticalBox(toolbar):SetPadding(pad(28,16))
    local scroll=new("ScrollBox")
    local slot=page:AddChildToVerticalBox(scroll)
    slot:SetSize({SizeRule=1,Value=1})
    slot:SetPadding({Left=32,Right=24,Top=0,Bottom=20})
    local rows={}
    local widths={.36,.145,.145,.145,.205}
    local function update(index,row)
      local old=rows[index]
      if not row then
        if old and old.shown then old.widget:SetVisibility(1); old.shown=false end
        return
      end
      if not old then
        old={widget=new("Border"),switcher=new("WidgetSwitcher")}
        old.widget:SetContent(old.switcher)
        scroll:AddChild(old.widget)
        rows[index]=old
      end
      if not old.shown then old.widget:SetVisibility(4); old.shown=true end
      local kind,depth=row.style,row.depth or 0
      local count=#row.cells
      old.layouts=old.layouts or {}
      local layout=old.layouts[count]
      if not layout then
        layout={line=new("HorizontalBox"),cells={},slots={},values={}}
        old.layouts[count]=layout
        old.switcher:AddChild(layout.line)
        for j=1,count do
          local cell=text("",13,ink,false)
          layout.cells[j]=cell
          cell:SetAutoWrapText(true)
          local slot=layout.line:AddChildToHorizontalBox(cell)
          slot:SetSize({SizeRule=1,Value=count==1 and 1 or widths[j]})
          slot:SetPadding({Left=0,Right=8,Top=0,Bottom=0})
          layout.slots[j]=slot
        end
      end
      if old.layout~=layout then
        old.switcher:SetActiveWidget(layout.line)
        old.layout=layout
      end
      if layout.depth~=depth then
        layout.slots[1]:SetPadding({Left=math.min(depth,10)*18,Right=8,Top=0,Bottom=0})
        layout.depth=depth
      end
      if old.kind~=kind or not old.styled then
        old.widget:SetBrushColor(kind=="heading" and active or kind=="stage" and surface or navy)
        old.widget:SetPadding(pad(14,kind=="detail" and 3 or 8))
        old.kind,old.styled=kind,true
      end
      if layout.kind~=kind or not layout.styled then
        local fg=kind=="fault" and red or kind=="section" and blue or
          (kind=="rack" or kind=="detail" or kind=="heading") and muted or ink
        for _,cell in ipairs(layout.cells) do tint(cell,fg) end
        layout.kind,layout.styled=kind,true
      end
      for j,value in ipairs(row.cells) do
        if value~=layout.values[j] then
          layout.cells[j]:SetText(FText((value:gsub("^%s+",""))))
          layout.values[j]=value
        end
      end
    end
    return {option=option,index=index,section="supply",number=1,page=page,
      first=first,second=second,prev=prev,nextPage=nextPage,position=position,
      scroll=scroll,update=update}
  end
  local panels={}
  local ok,err=pcall(function()
    for i,option in ipairs(options) do
      local panel=makePage(option,i)
      panels[i]=panel
      f.Pages:AddChild(panel.page)
      assert(f.Pages:GetChildIndex(panel.page)>=0,"Company page rejected")
    end
    f.Rail.ItemBox:AddChild(sidebar)
    assert(f.Rail.ItemBox:GetChildIndex(sidebar)>=0,"Company navigation rejected")
  end)
  if not ok then
    sidebar:RemoveFromParent()
    for _,panel in ipairs(panels) do panel.page:RemoveFromParent() end
    error(err)
  end
  return {menu=menu,rail=f.Rail,header=f.Header,pages=f.Pages,sidebar=sidebar,tabs=tabs,panels=panels}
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
  s.current.task=nil
  if valid(s.pages) and same(s.pages:GetActiveWidget(),s.current.page) and valid(s.previous) then
    s.pages:SetActiveWidget(s.previous)
  end
  if valid(s.title) and s.title:GetText():ToString()==s.current.option.title then s.title:SetText(FText(s.oldTitle)) end
  for _,part in ipairs(s.hidden) do
    if valid(part.widget) then part.widget:SetVisibility(part.visibility) end
  end
  s.hidden={}
end
local function open(s)
  s.previous=s.pages:GetActiveWidget()
  s.hidden={}
  s.open=true
  if valid(s.header) then
    s.title=s.header.TitleText
    if valid(s.title) then
      s.oldTitle=s.title:GetText():ToString()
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
local PAGE_SIZE=14
local function display(s,number)
  local view=s.view
  local data=view and view[s.section] or {}
  local head=math.min(#data,s.option.headers or 0)
  s.total=math.max(1,math.ceil((#data-head)/PAGE_SIZE))
  s.number=math.max(1,math.min(number,s.total))
  local label=view and ("Page %d of %d"):format(s.number,s.total) or "Reading equipment..."
  if s.label~=label then s.position:SetText(FText(label)); s.label=label end
  local visibility=s.total>1 and 0 or 1
  s.prev.widget:SetVisibility(visibility)
  s.nextPage.widget:SetVisibility(visibility)
  s.pending={data=data,head=head,offset=(s.number-1)*PAGE_SIZE,nextRow=1}
end

local function paintRows(s)
  local work=s.pending
  if not work then return end
  for i=work.nextRow,math.min(PAGE_SIZE+2,work.nextRow+3) do
    local index=i<=work.head and i or i+work.offset
    s.update(i,i<=work.head+PAGE_SIZE and work.data[index] or nil)
    work.nextRow=i+1
  end
  if work.nextRow>PAGE_SIZE+2 then s.pending=nil end
end

local function selectTab(s,index)
  if not s.open then open(s) end
  if s.current then s.current.task=nil end
  local panel=s.panels[index]
  s.current=panel
  s.pages:SetActiveWidget(panel.page)
  if valid(s.title) then s.title:SetText(FText(panel.option.title)) end
  panel.elapsed=panel.option.refresh
  display(panel,panel.number)
end

function M.start(option)
  -- Both standalone copies use the ModKit event bus to share one rail and timer.
  local event="jconet:company-systems-v1"
  if DCT.emit(event,option)>0 then return end
  local options={option}
  DCT.on(event,function(entry)
    options[#options+1]=entry
    table.sort(options,function(a,b) return a.order<b.order end)
  end)
  local helpers=get(function() return require("UEHelpers") end)
  local s,wait,warned,hud=nil,0,false,nil
  local function localMenu()
    if not valid(hud) then hud=localHud(helpers) end
    if valid(hud) then return company(hud) end
  end
  local function reset()
    if s then
      get(function() close(s) end)
      get(function() s.sidebar:RemoveFromParent() end)
      for _,panel in ipairs(s.panels) do get(function() panel.page:RemoveFromParent() end) end
    end
    s,wait,warned,hud=nil,0,false,nil
  end
  DCT.on("map_loaded",reset)
  DCT.key("LEFT_MOUSE_BUTTON",function()
    if not s or not same(localMenu(),s.menu) then return end
    for i,tab in ipairs(s.tabs) do
      if tab.widget:IsHovered() then
        if s.open and s.current.index==i then close(s) else selectTab(s,i) end
        return
      end
    end
    if not s.open then return end
    if s.rail:IsHovered() then close(s); return end
    local panel=s.current
    if panel.first.widget:IsHovered() or panel.second.widget:IsHovered() then
      if panel.second.widget:IsHovered() and panel.option.action then
        panel.option.action()
        panel.elapsed=panel.option.refresh
        return
      end
      panel.section=panel.second.widget:IsHovered() and "drain" or "supply"
      panel.scroll:ScrollToStart()
      display(panel,1)
    elseif panel.total>1 and (panel.prev.widget:IsHovered() or panel.nextPage.widget:IsHovered()) then
      panel.scroll:ScrollToStart()
      display(panel,panel.number+(panel.prev.widget:IsHovered() and -1 or 1))
    end
  end)
  local function tick()
    local menu=localMenu()
    if not menu then if s then close(s) end; return end
    if s and (not same(menu,s.menu) or not valid(s.pages) or not valid(s.sidebar)) then reset() end
    if not s then
      if wait>0 then wait=wait-1; return end
      wait=20
      local f=assert(frame(menu),"Company rail or page switcher unavailable")
      s=mount(menu,f,options)
      DCT.log("Systems mounted in Company")
    end
    if s.open and not same(s.pages:GetActiveWidget(),s.current.page) then close(s) end
    for i,tab in ipairs(s.tabs) do paint(tab,s.open and s.current.index==i) end
    if not s.open then return end
    local panel=s.current
    if panel.elapsed%250==0 and valid(s.title) and s.title:GetText():ToString()~=panel.option.title then
      s.title:SetText(FText(panel.option.title))
    end
    paint(panel.first,panel.section=="supply")
    paint(panel.second,panel.section=="drain")
    if panel.total>1 then paint(panel.prev,false); paint(panel.nextPage,false) end
    panel.elapsed=panel.elapsed+25
    if not panel.task and panel.elapsed>=panel.option.refresh then
      panel.elapsed=0
      panel.task=coroutine.create(panel.option.render)
    end
    if panel.task then
      local ok,result=coroutine.resume(panel.task,coroutine.yield)
      if not ok then panel.task=nil; error(result) end
      if coroutine.status(panel.task)=="dead" then
        panel.task=nil
        panel.view=result
        display(panel,panel.number)
      end
    end
    paintRows(panel)
  end
  local idle=4
  DCT.every(25,function()
    if not s or not s.open then
      idle=(idle+1)%5
      if idle~=0 then return end
    end
    local ok,err=pcall(tick)
    if not ok and not warned then
      DCT.warn("Company Systems: %s",tostring(err))
      warned=true
    end
  end)
end
return M
