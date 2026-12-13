package.path = "CduCheck/?.lua;" .. package.path
local options, refresh, hotkey, notify, logs = {}, nil, nil, 0, 0
DCT = {
  config = function(defaults)
    for key, value in pairs(options) do defaults[key] = value end
    return defaults
  end,
  key = function(name, _, fn) assert(name == "F4"); hotkey = fn end,
  game_state = function() return nil end,
  log = function() logs = logs + 1 end,
}
FindFirstOf = function()
  return {IsValid = function() return true end, PushNotification = function() notify = notify + 1 end}
end
FText = function(value) return value end
package.loaded.company_panel = {start = function(panel) refresh = panel.refresh end}
dofile("CduCheck/main.lua")
assert(refresh == 1200)
hotkey()
assert(logs == 1 and notify == 1)
options = {show_tab_panel = false, max_fault_toasts = 0, panel_refresh_ms = 2400}
refresh = nil
dofile("CduCheck/main.lua")
assert(refresh == nil)
hotkey()
assert(logs == 2 and notify == 1)
options = {show_tab_panel = "false", max_fault_toasts = 99, panel_refresh_ms = 9000}
dofile("CduCheck/main.lua")
assert(refresh == 1200)
hotkey()
assert(logs == 3 and notify == 2)
options = {panel_refresh_ms = 2400}
dofile("CduCheck/main.lua")
assert(refresh == 2400)
print("CDU launcher config: defaults, quiet mode, panel toggle, custom refresh and invalid values passed.")
