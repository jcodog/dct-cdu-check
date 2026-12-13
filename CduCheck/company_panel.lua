local M = {}
local function get(f)
  local ok, value = pcall(f)
  if ok then return value end
end
local function valid(o) return o and get(function() return o:IsValid() end) == true end

local function company_menu(helpers)
  local pc = helpers and get(helpers.GetPlayerController)
  if not valid(pc) then pc = DCT.player() end
  if not valid(pc) then return end
  local hud = get(function() return pc:GetHUD() end)
  if not valid(hud) then hud = get(function() return pc.MyHUD end) end
  if not valid(hud) then return end
  local menu = get(function() return hud.CompanyMenuWidget end)
  if not valid(menu) then return end
  local open = get(function() return hud:IsCompanyMenuOpen() end)
  if open == true or (open == nil and get(function() return menu:IsVisible() end) == true) then
    return menu
  end
end

local function mount(menu, options)
  local tree = menu.WidgetTree
  local root = tree.RootWidget
  local canvas = StaticFindObject("/Script/UMG.CanvasPanel")
  local overlay = StaticFindObject("/Script/UMG.Overlay")
  local queue, parent, is_canvas = {root}, nil, false
  for i = 1, 40 do
    local item = queue[i]
    if not item then break end
    if valid(item) then
      if valid(canvas) and item:IsA(canvas) then parent, is_canvas = item, true; break end
      if valid(overlay) and item:IsA(overlay) then parent = item; break end
      local n = get(function() return item:GetChildrenCount() end) or 0
      for j = 0, math.min(n, 16)-1 do
        local child = get(function() return item:GetChildAt(j) end)
        if valid(child) then queue[#queue+1] = child end
      end
    end
  end
  if not parent then error("Company menu has no usable CanvasPanel or Overlay") end

  local function new(kind)
    local cls = StaticFindObject("/Script/UMG."..kind)
    if not valid(cls) then error("UMG class missing: "..kind) end
    local object = StaticConstructObject(cls, tree)
    if not valid(object) then error("Could not construct "..kind) end
    return object
  end
  local function text(value)
    local w = new("TextBlock")
    w:SetText(FText(value))
    w:SetVisibility(3)
    return w
  end
  local function button(box, label)
    local b = new("Button")
    b:SetContent(text(label))
    box:AddChildToVerticalBox(b)
    return b
  end

  local col = new("VerticalBox")
  local toggle = button(col, options.title)
  local body = new("Border")
  body:SetBrushColor({R=0.025,G=0.04,B=0.07,A=0.99})
  body:SetPadding({Left=14,Top=10,Right=14,Bottom=10})
  local content = new("VerticalBox")
  content:AddChildToVerticalBox(text(options.title))
  local action = options.action and button(content, options.action_label)
  local size = new("SizeBox")
  size:SetWidthOverride(490)
  size:SetHeightOverride(320)
  local scroll = new("ScrollBox")
  local report = text("")
  report:SetAutoWrapText(true)
  scroll:AddChild(report)
  size:SetContent(scroll)
  content:AddChildToVerticalBox(size)
  body:SetContent(content)
  body:SetVisibility(2)
  col:AddChildToVerticalBox(body)
  if is_canvas then
    local slot = parent:AddChildToCanvas(col)
    if not valid(slot) then error("Canvas did not return a slot") end
    slot:SetAutoSize(true)
    local edge = options.left and 0 or 1
    slot:SetAnchors({Minimum={X=edge,Y=0},Maximum={X=edge,Y=0}})
    slot:SetAlignment({X=edge,Y=0})
    slot:SetPosition({X=options.left and 280 or -16,Y=options.top})
    slot:SetZOrder(50)
  else
    local slot = parent:AddChildToOverlay(col)
    if not valid(slot) then error("Overlay did not return a slot") end
    slot:SetHorizontalAlignment(options.left and 1 or 3)
    slot:SetVerticalAlignment(1)
    slot:SetPadding({Left=options.left and 280 or 0,Top=options.top,Right=16,Bottom=0})
  end
  return {toggle=toggle,body=body,report=report,action=action,open=false,elapsed=0}
end

function M.start(options)
  local helpers = get(function() return require("UEHelpers") end)
  local current, state, attempts, ticks
  local function reset()
    current, state, attempts, ticks = nil, nil, 0, 0
  end
  reset()
  DCT.on("map_loaded", reset)
  DCT.log("%s registered for the Tab company menu.", options.title)
  DCT.every(40, function()
    local menu = company_menu(helpers)
    if not valid(menu) then
      if state then
        state.toggle_down,state.action_down=false,false
        if state.open then
          state.open=false
          get(function() state.body:SetVisibility(2) end)
        end
      end
      return
    end
    local id = get(function() return menu:GetAddress() end) or menu
    if current ~= id then
      current, state, attempts, ticks = id, nil, 0, 0
    end
    if not state then
      ticks=ticks+1
      if attempts>=2 or (attempts==1 and ticks<25) then return end
      attempts=attempts+1
      local ok, mounted = pcall(mount,menu,options)
      if not ok then
        DCT.warn("%s could not mount: %s",options.title,tostring(mounted))
        return
      end
      state=mounted
      DCT.log("%s mounted in the Tab company menu.",options.title)
    end
    if not valid(state.toggle) then return end
    local function pressed(widget)
      return valid(widget) and get(function() return widget:IsPressed() end)==true
    end
    local down=pressed(state.toggle)
    if down and not state.toggle_down then
      state.open=not state.open
      state.body:SetVisibility(state.open and 0 or 2)
      state.elapsed=options.refresh
    end
    state.toggle_down=down
    if state.open then
      local action=pressed(state.action)
      if action and not state.action_down then options.action(); state.elapsed=options.refresh end
      state.action_down=action
      state.elapsed=state.elapsed+40
      if state.elapsed>=options.refresh then
        local ok,value=pcall(options.render)
        state.report:SetText(FText(ok and value or "Live data unavailable. See UE4SS.log."))
        if not ok and not state.warned then
          state.warned=true
          DCT.warn("%s could not read live data: %s",options.title,tostring(value))
        end
        state.elapsed=0
      end
    end
  end)
end
return M
