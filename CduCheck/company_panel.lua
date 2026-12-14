local M={}
local function get(f)
  local ok,value=pcall(f)
  if ok then return value end
end
local function valid(w) return w and get(function() return w:IsValid() end)==true end
local function same(a,b)
  return valid(a) and valid(b) and (a==b or a:GetAddress()==b:GetAddress())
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
  local found,heading
  for i=1,180 do
    local w=queue[i]
    if not w then break end
    if valid(w) and not seen[w:GetAddress()] then
      seen[w:GetAddress()]=true
      if not found and get(function() return valid(w.Rail) and valid(w.Rail.ItemBox) and valid(w.Pages) end) then
        found=w
        heading=get(function() return w.Header end) or heading
      end
      if not valid(heading) and get(function() return valid(w.TitleText) and valid(w.SubtitleText) end) then heading=w end
      if valid(found) and valid(heading) then return found,heading end
      local root=get(function() return w.WidgetTree.RootWidget end)
      if valid(root) then queue[#queue+1]=root end
      for j=0,(get(function() return w:GetChildrenCount() end) or 0)-1 do
        queue[#queue+1]=w:GetChildAt(j)
      end
    end
  end
  return found,heading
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
local function mount(menu,f,options,heading)
  local font=StaticFindObject("/Game/DCT/UI/Fonts/F_DCT_UI.F_DCT_UI")
  local classes={}
  local function new(kind)
    assert(valid(menu),"Expired Company menu")
    if not valid(classes[kind]) then classes[kind]=StaticFindObject("/Script/UMG."..kind) end
    assert(valid(classes[kind]),"Missing UMG "..kind)
    local w=StaticConstructObject(classes[kind],menu.WidgetTree)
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
  local stock={}
  get(function()
    f.Rail.Items:ForEach(function(_,entry)
      local item=entry:get()
      if valid(item) and valid(item.Button) then table.insert(stock,item) end
    end)
  end)
  if #stock==0 then
    local list=f.Rail.ItemBox
    for i=0,list:GetChildrenCount()-1 do
      local item=list:GetChildAt(i)
      if valid(item) and valid(item.Button) then table.insert(stock,item) end
    end
  end
  local function copyFont(dst,src)
    dst.Font.FontObject=src.Font.FontObject
    dst.Font.TypefaceFontName=src.Font.TypefaceFontName
    dst.Font.Size=src.Font.Size
  end
  local function decorate(tab,choice)
    if not choice.glyph or not utf8 then return end
    for _,item in ipairs(stock) do
      if valid(item) and valid(item.IconGlyph) and valid(item.IconGlyph.Font.FontObject) then
        local like=item.IconGlyph
        local glyph=utf8.char(choice.glyph)
        local lib=StaticFindObject("/Script/Engine.Default__KismetStringLibrary")
        if valid(lib) and lib:Len(glyph)~=1 then return end
        local line,holder=new("HorizontalBox"),new("SizeBox")
        local icon=text(glyph,16,muted,false)
        copyFont(icon,like)
        if valid(item.LabelText) then copyFont(tab.caption,item.LabelText) end
        local box=like:GetParent()
        local width=valid(box) and get(function() return box.WidthOverride end)
        holder:SetWidthOverride(type(width)=="number" and width>0 and width or 20)
        local slot=holder:SetContent(icon)
        if valid(slot) then slot:SetHorizontalAlignment(2); slot:SetVerticalAlignment(2) end
        line:AddChildToHorizontalBox(holder):SetPadding({Left=0,Right=10,Top=0,Bottom=0})
        tab.widget:SetContent(line)
        line:AddChildToHorizontalBox(tab.caption):SetVerticalAlignment(2)
        tab.widget:SetPadding({Left=15,Top=10,Right=6,Bottom=10})
        tab.icon=icon
        return true
      end
    end
  end
  local sidebar=new("VerticalBox")
  sidebar:AddChildToVerticalBox(text("SYSTEMS",13,muted,true)):SetPadding(pad(12,10))
  local tabs={}
  for i,option in ipairs(options) do
    local tab=control(option.title,true)
    if option.glyph and not get(function() return decorate(tab,option) end) then
      DCT.log("Stock icon slot unavailable for %s",option.title)
    end
    tab.accent=box(tab.widget,navy,{Left=3,Top=0,Right=0,Bottom=0})
    sidebar:AddChildToVerticalBox(tab.accent)
    tabs[i]=tab
  end
  local function makePage(option,index,page)
    assert(valid(menu) and valid(page),"Expired Company tree")
    local toolbar=new("HorizontalBox")
    local first,second,prev,nextPage=control(option.first),control(option.second),control("Previous"),control("Next")
    local position=text("",13,muted,false)
    local function tool(w)
      toolbar:AddChildToHorizontalBox(w):SetPadding(pad(4,0))
    end
    tool(first.widget)
    tool(second.widget)
    if not option.action then second.widget:SetVisibility(1) end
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
        if old and old.shown and valid(old.widget) then old.widget:SetVisibility(1); old.shown=false; old.key=nil; old.action=nil end
        return
      end
      if not old then
        old={widget=new("Border"),switcher=new("WidgetSwitcher")}
        old.widget:SetContent(old.switcher)
        scroll:AddChild(old.widget)
        rows[index]=old
      end
      assert(valid(old.widget) and valid(old.switcher),"Expired row")
      old.action=row.onClick
      if not old.shown or old.key~=row.key then
        old.widget:SetVisibility(row.key and 0 or 4)
        old.key,old.shown=row.key,true
      end
      local kind,depth=row.style,row.depth or 0
      local count=#row.cells
      old.layouts=old.layouts or {}
      local layout=old.layouts[count]
      local created=not layout
      if not layout then
        layout={line=new("HorizontalBox"),cells={},slots={},values={}}
        old.layouts[count]=layout
        old.switcher:AddChild(layout.line)
        for j=1,count do
          local cell=text("",14,ink,false)
          layout.cells[j]=cell
          cell:SetAutoWrapText(true)
          local slot=layout.line:AddChildToHorizontalBox(cell)
          slot:SetSize({SizeRule=1,Value=count==1 and 1 or widths[j]})
          slot:SetPadding({Left=0,Right=8,Top=0,Bottom=0})
          layout.slots[j]=slot
        end
      end
      if old.layout~=layout then
        assert(valid(layout.line),"Expired layout")
        old.switcher:SetActiveWidget(layout.line)
        old.layout=layout
      end
      if layout.depth~=depth then
        assert(valid(layout.slots[1]),"Expired slot")
        layout.slots[1]:SetPadding({Left=math.min(depth,10)*18,Right=8,Top=0,Bottom=0})
        layout.depth=depth
      end
      if old.kind~=kind or not old.styled then
        old.widget:SetBrushColor(kind=="heading" and active or (kind=="stage" or kind=="control") and surface or navy)
        old.widget:SetPadding(pad(14,kind=="detail" and 3 or 8))
        old.kind,old.styled=kind,true
      end
      if layout.kind~=kind or not layout.styled then
        local fg=kind=="fault" and red or kind=="section" and blue or
          (kind=="rack" or kind=="detail" or kind=="heading") and muted or ink
        for j,cell in ipairs(layout.cells) do
          assert(valid(cell),"Expired text")
          tint(cell,kind=="control" and j==5 and blue or kind=="fault" and j~=5 and #layout.cells>1 and ink or fg)
        end
        layout.kind,layout.styled=kind,true
      end
      for j,value in ipairs(row.cells) do
        if value~=layout.values[j] then
          assert(valid(layout.cells[j]),"Expired text")
          layout.cells[j]:SetText(FText((value:gsub("^%s+",""))))
          layout.values[j]=value
        end
      end
      return created
    end
    return {rows=rows,option=option,index=index,section="supply",number=1,page=page,
      first=first,second=second,prev=prev,nextPage=nextPage,position=position,
      scroll=scroll,update=update}
  end
  local panels={}
  local ok,err=pcall(function()
    for i,option in ipairs(options) do
      local panel={page=new("VerticalBox"),option=option,index=i}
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
  return {stands={TitleText=new("TextBlock"),SubtitleText=new("TextBlock")},makePage=makePage,stock=stock,menu=menu,rail=f.Rail,header=valid(heading) and heading or menu.Header,pages=f.Pages,sidebar=sidebar,tabs=tabs,panels=panels}
end

local function paint(control,selected)
  if not valid(control.widget) or not valid(control.caption) then return end
  local hover=control.widget:IsHovered()
  local state=selected and 2 or hover and 1 or 0
  if control.state==state then return end
  control.state=state
  control.widget:SetBrushColor(state>0 and active or control.side and navy or surface)
  if valid(control.accent) then control.accent:SetBrushColor(selected and blue or navy) end
  local fg=selected and gold or hover and ink or muted
  tint(control.caption,fg)
  if valid(control.icon) then tint(control.icon,fg) end
end
local function header(s)
  local choice=s.current.option
  for _,part in ipairs(s.texts) do
    local value=choice[part.key] or ""
    if valid(part.widget) and part.widget:GetText():ToString()~=value then
      part.widget:SetText(FText(value))
    end
  end
  for _,part in ipairs(s.hidden) do
    if valid(part.widget) and part.widget:GetVisibility()~=1 then part.widget:SetVisibility(1) end
  end
  local items=s.selected and {s.selected} or s.stock
  for _,item in ipairs(items) do
    if valid(item) and valid(item.Button) and get(function() return item.Button:IsSelected() end) then
      if not s.selected then
        s.selected=item
        s.opacity=valid(item.SelectedBar) and get(function() return item.SelectedBar:GetRenderOpacity() end) or 1
      end
      item.Button:SetSelected(false)
      -- Stock rail text and glyphs retain their own selected colour.
      if valid(item.LabelText) then tint(item.LabelText,muted) end
      if valid(item.IconGlyph) then tint(item.IconGlyph,muted) end
      if valid(item.SelectedBar) then item.SelectedBar:SetRenderOpacity(0) end
    end
  end
end
local function close(s)
  if not s.open then return end
  s.open=false
  s.current.task=nil
  local moved=valid(s.pages) and not same(s.pages:GetActiveWidget(),s.current.page)
  if not moved and valid(s.pages) and valid(s.previous) then s.pages:SetActiveWidget(s.previous) end
  for _,part in ipairs(s.texts) do
    if valid(part.widget) and valid(s.header) and same(s.header[part.field],part.stand) then
      s.header[part.field]=part.widget
      part.widget:SetText(part.stand:GetText())
    elseif valid(part.widget) and part.widget:GetText():ToString()==(s.current.option[part.key] or "") then
      part.widget:SetText(FText(part.old))
    end
  end
  for _,part in ipairs(s.hidden) do
    if valid(part.widget) then part.widget:SetVisibility(part.visibility) end
  end
  if valid(s.selected) then
    if valid(s.selected.Button) and not moved then
      s.selected.Button:SetSelected(true)
      if valid(s.selected.LabelText) then tint(s.selected.LabelText,gold) end
      if valid(s.selected.IconGlyph) then tint(s.selected.IconGlyph,gold) end
    end
    if valid(s.selected.SelectedBar) then s.selected.SelectedBar:SetRenderOpacity(s.opacity) end
  end
  for _,tab in ipairs(s.tabs) do tab.state=nil end
end
local function open(s)
  s.previous=s.pages:GetActiveWidget()
  s.hidden,s.texts,s.selected={},{},nil
  s.open=true
  if valid(s.header) then
    for field,key in pairs({TitleText="title",SubtitleText="subtitle"}) do
      local w=s.header[field]
      if key=="title" then
        local titleBox=s.header.TitleBox
        local visible=valid(titleBox) and get(function() return titleBox:GetContent() end)
        if valid(visible) and get(function() return visible:GetText() end) then w=visible end
      end
      if valid(w) then
        -- Stock refreshes keep writing the last native page title. Give those
        -- writes a separate target and restore its latest value on exit.
        local part={widget=w,key=key,field=field,old=w:GetText():ToString()}
        table.insert(s.texts,part)
        local stand=s.stands[field]
        if not valid(stand) then
          stand=StaticConstructObject(StaticFindObject("/Script/UMG.TextBlock"),s.menu.WidgetTree)
          s.stands[field]=stand
        end
        if valid(stand) and same(w,s.header[field]) then
          stand:SetText(w:GetText())
          part.stand=stand
          pcall(function() s.header[field]=stand end)
        end
      end
    end
    for _,field in ipairs({"ActionStack","TileBox"}) do
      local w=s.header[field]
      if valid(w) then table.insert(s.hidden,{widget=w,visibility=w:GetVisibility()}) end
    end
  end
end
local PAGE_SIZE=14
local function display(s,number)
  local view=s.view
  if view and view.action and view.action~=s.action and valid(s.second.caption) then
    s.second.caption:SetText(FText(view.action))
    s.action=view.action
  end
  local drainage=view and view.drain and #view.drain>0
  if not drainage then s.section="supply" end
  local showSecond=drainage or s.option.action~=nil
  if showSecond~=s.showSecond and valid(s.second.widget) then
    s.second.widget:SetVisibility(showSecond and 0 or 1)
    s.showSecond=showSecond
  end
  local data=view and view[s.section] or {}
  local head=math.min(#data,s.option.headers or 0)
  local at=s.section=="supply" and s.expanded and view and view.index and view.index[s.expanded]
  local extra=at and data[at].details or {}
  s.total=math.max(1,math.ceil((#data+#extra-head)/PAGE_SIZE))
  s.number=math.max(1,math.min(number,s.total))
  local label=s.failure or view and (s.total>1 and ("Page %d of %d"):format(s.number,s.total) or "") or "Loading..."
  if s.label~=label and valid(s.position) then s.position:SetText(FText(label)); s.label=label end
  local visibility=s.total>1 and 0 or 1
  if visibility~=s.nav and valid(s.prev.widget) and valid(s.nextPage.widget) then
    s.prev.widget:SetVisibility(visibility)
    s.nextPage.widget:SetVisibility(visibility)
    s.nav=visibility
  end
  if not view and #s.rows==0 then return end
  s.pending={data=data,head=head,offset=(s.number-1)*PAGE_SIZE,nextRow=1,at=at,extra=extra}
end

local function paintRows(s)
  local work=s.pending
  if not work or not valid(s.scroll) then return end
  for i=work.nextRow,math.min(PAGE_SIZE+2,work.nextRow+3) do
    local index=i<=work.head and i or i+work.offset
    local row=work.data[index]
    if work.at and index>work.at then
      row=work.extra[index-work.at] or work.data[index-#work.extra]
    end
    if row and row.key and not row.onClick then
      local cells={index==work.at and "-   " or "+   "}
      cells[1]=cells[1]..row.cells[1]
      for j=2,#row.cells do cells[j]=row.cells[j] end
      row={key=row.key,style=row.style,cells=cells}
    end
    local created=s.update(i,i<=work.head+PAGE_SIZE and row or nil)
    work.nextRow=i+1
    if created then break end
  end
  if work.nextRow>PAGE_SIZE+2 then s.pending=nil end
end

local function selectTab(s,index)
  local panel=s.panels[index]
  if not panel or not valid(panel.page) or not valid(s.pages) then return end
  if not s.open then open(s) end
  if s.current then s.current.task=nil end
  s.current=panel
  s.pages:SetActiveWidget(panel.page)
  header(s)
  for i,tab in ipairs(s.tabs) do paint(tab,i==index) end
  if panel.scroll then
    if panel.failure then panel.failure=nil; panel.elapsed=panel.option.refresh end
    if not panel.view or not panel.completed or os.time()-panel.completed>=panel.option.refresh/1000 then
      panel.elapsed=panel.option.refresh
    end
    display(panel,panel.number)
  end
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
  local s,wait,hud=nil,0,nil
  local warned={}
  local function warn(err)
    local msg=tostring(err):gsub("0x%x+","<address>")
    if not warned[msg] then warned[msg]=true; DCT.warn("Company Systems: %s",msg) end
  end
  local function localMenu()
    if not valid(hud) then hud=localHud(helpers) end
    if valid(hud) then return company(hud) end
  end
  local function reset()
    if s then
      get(function() close(s) end)
      if valid(s.sidebar) then s.sidebar:RemoveFromParent() end
      for _,panel in ipairs(s.panels) do if valid(panel.page) then panel.page:RemoveFromParent() end end
    end
    s,wait,hud=nil,0,nil
  end
  DCT.on("map_loaded",reset)
  local function click()
    if not s or not same(localMenu(),s.menu) or not valid(s.pages) then return end
    for i,tab in ipairs(s.tabs) do
      if valid(tab.widget) and tab.widget:IsHovered() then
        if s.open and s.current.index==i then close(s) else selectTab(s,i) end
        return
      end
    end
    if not s.open then return end
    if valid(s.rail) and s.rail:IsHovered() then close(s); return end
    local panel=s.current
    if not valid(panel.page) or not valid(panel.scroll) or not valid(panel.first.widget) or not valid(panel.second.widget) then return end
    for _,entry in ipairs(panel.rows) do
      if entry.key and valid(entry.widget) and entry.widget:IsHovered() then
        if entry.action then
          entry.action()
          panel.task,panel.pending,panel.elapsed=nil,nil,panel.option.refresh
          return
        end
        panel.expanded=entry.key~=panel.expanded and entry.key or nil
        display(panel,panel.number)
        return
      end
    end
    if panel.first.widget:IsHovered() and panel.failure then
      panel.failure=nil
      panel.elapsed=panel.option.refresh
      display(panel,panel.number)
      return
    end
    if panel.first.widget:IsHovered() or (panel.showSecond and panel.second.widget:IsHovered()) then
      if panel.second.widget:IsHovered() and panel.option.action then
        panel.option.action()
        panel.elapsed=panel.option.refresh
        return
      end
      panel.section=panel.second.widget:IsHovered() and "drain" or "supply"
      panel.scroll:ScrollToStart()
      display(panel,1)
    elseif panel.total>1 and valid(panel.prev.widget) and valid(panel.nextPage.widget) and (panel.prev.widget:IsHovered() or panel.nextPage.widget:IsHovered()) then
      panel.scroll:ScrollToStart()
      display(panel,panel.number+(panel.prev.widget:IsHovered() and -1 or 1))
    end
  end
  DCT.key("LEFT_MOUSE_BUTTON",function()
    local ok,err=pcall(click)
    if not ok then warn(err) end
  end)
  local function tick()
    local menu=localMenu()
    if not menu then if s and s.open then close(s) end; return end
    if s and (not same(menu,s.menu) or not valid(s.pages) or not valid(s.sidebar)) then reset() end
    if not s then
      if wait>0 then wait=wait-1; return end
      wait=20
      local f,heading=frame(menu)
      assert(valid(f),"Company rail or page switcher unavailable")
      local snapshot={}
      for i,item in ipairs(options) do snapshot[i]=item end
      s=mount(menu,f,snapshot,heading)
      DCT.log("Systems mounted in Company")
    end
    if s.open and not same(s.pages:GetActiveWidget(),s.current.page) then close(s) end
    for i,tab in ipairs(s.tabs) do paint(tab,s.open and s.current.index==i) end
    if not s.open then return end
    local panel=s.current
    if not panel.scroll then
      panel=s.makePage(panel.option,panel.index,panel.page)
      s.current,s.panels[panel.index]=panel,panel
      panel.elapsed=panel.option.refresh
      display(panel,1)
      return
    end
    if not valid(panel.page) or not valid(panel.scroll) or not valid(s.rail) then reset(); return end

    local generation=panel.option.generation
    if generation and generation()~=panel.generation then
      panel.generation=generation()
      panel.task,panel.view,panel.failure,panel.elapsed=nil,nil,nil,panel.option.refresh
      display(panel,1)
    end
    paint(panel.first,panel.section=="supply")
    if panel.showSecond then paint(panel.second,panel.section=="drain") end
    if panel.total>1 then paint(panel.prev,false); paint(panel.nextPage,false) end
    panel.elapsed=panel.elapsed+25
    if not panel.task and not panel.failure and not panel.pending and panel.elapsed>=panel.option.refresh then
      panel.task=panel.option.render
    end
    if panel.task then
      -- Invoke on the registered ModKit timer state. A function result is
      -- the next tick's work, a table is a complete page snapshot.
      local ok,result=pcall(panel.task)
      if ok and type(result)=="function" then
        panel.task=result
      else
        panel.task=nil
        panel.elapsed=0
        if ok and type(result)=="table" and type(result.supply)=="table" then
          panel.completed=os.time()
          panel.view=result
        else
          panel.failure=(panel.view and "Refresh failed. " or "Load failed. ")..
            "Select "..panel.option.first.." to retry."
          warn(ok and "Missing page data" or result)
        end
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
    if not ok then warn(err) end
  end)
end
return M
