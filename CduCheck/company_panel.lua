local M={}
local function try(f) local ok,v=pcall(f); if ok then return v end end
local function valid(o) return o and try(function() return o:IsValid() end)==true end
local function widget(tree,kind)
  local c=StaticFindObject("/Script/UMG."..kind)
  if not valid(c) then error("UMG class missing: "..kind) end
  local w=StaticConstructObject(c,tree)
  if not valid(w) then error("Could not construct "..kind) end
  return w
end

function M.start(render, refresh_ms)
  local state, failure, showing
  local function mount(menu)
    local tree=menu.WidgetTree
    local root=tree.RootWidget
    local overlay=StaticFindObject("/Script/UMG.Overlay")
    local canvas=StaticFindObject("/Script/UMG.CanvasPanel")
    local isCanvas=valid(canvas) and root:IsA(canvas)
    local isOverlay=valid(overlay) and root:IsA(overlay)
    if not (isCanvas or isOverlay) then error("Company menu root is not an Overlay or CanvasPanel") end
    local col=widget(tree,"VerticalBox")
    local button=widget(tree,"Button")
    local title=widget(tree,"TextBlock")
    title:SetText(FText("Cooling diagnostics"))
    button:SetContent(title)
    col:AddChildToVerticalBox(button)
    local frame=widget(tree,"Border")
    frame:SetBrushColor({R=0.025,G=0.04,B=0.06,A=0.98})
    frame:SetPadding({Left=14,Top=12,Right=14,Bottom=12})
    local sized=widget(tree,"SizeBox")
    sized:SetWidthOverride(560)
    sized:SetHeightOverride(480)
    local scroll=widget(tree,"ScrollBox")
    local text=widget(tree,"TextBlock")
    text:SetAutoWrapText(true)
    scroll:AddChild(text)
    sized:SetContent(scroll)
    frame:SetContent(sized)
    col:AddChildToVerticalBox(frame)
    frame:SetVisibility(2)
    if isCanvas then
      local slot=root:AddChildToCanvas(col)
      slot:SetAutoSize(true)
      slot:SetAnchors({Minimum={X=1,Y=0},Maximum={X=1,Y=0}})
      slot:SetAlignment({X=1,Y=0})
      slot:SetPosition({X=-16,Y=68})
      slot:SetZOrder(50)
    else
      local slot=root:AddChildToOverlay(col)
      slot:SetHorizontalAlignment(3)
      slot:SetVerticalAlignment(1)
      slot:SetPadding({Left=8,Top=68,Right=16,Bottom=8})
    end
    return {menu=menu,button=button,body=frame,text=text,open=false,down=false,elapsed=0}
  end

  DCT.on("map_loaded",function() state,failure,showing=nil,nil,nil end)
  DCT.every(150,function()
    local pc=DCT.player()
    local hud=valid(pc) and try(function() return pc:GetHUD() end)
    local open=valid(hud) and try(function() return hud:IsCompanyMenuOpen() end)
    if not open then showing=false; return end
    local menu=try(function() return hud.CompanyMenuWidget end)
    if not valid(menu) then return end
    local addr=try(function() return menu:GetAddress() end)
    if not state or state.addr~=addr or not valid(state.button) then
      if failure==addr then return end
      local ok,v=pcall(mount,menu)
      if not ok then failure=addr;DCT.warn("Company menu panel unavailable: %s",tostring(v));return end
      state=v
      state.addr=addr
      DCT.log("Cooling diagnostics mounted in the Tab company menu.")
    end
    if not showing then state.down=false; showing=true end
    local down=try(function() return state.button:IsPressed() end)==true
    if down and not state.down then
      state.open=not state.open
      state.body:SetVisibility(state.open and 0 or 2)
      state.elapsed=refresh_ms
    end
    state.down=down
    if state.open then
      state.elapsed=state.elapsed+150
      if state.elapsed>=refresh_ms then
        local ok,value=pcall(render)
        state.text:SetText(FText(ok and value or "Cooling data unavailable. Check UE4SS.log."))
        if not ok and not state.warned then state.warned=true;DCT.warn("Cooling snapshot failed: %s",tostring(value)) end
        state.elapsed=0
      end
    end
  end)
end
return M
