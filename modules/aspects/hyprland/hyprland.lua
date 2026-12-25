local LG = 'LG Electronics LG HDR WQHD'

hl.config({
  general = {
    layout = 'master',
    gaps_in = 5,
    gaps_out = 5,
    border_size = 5,
    col = {
      active_border = { colors = { 'rgba(33ccffee)', 'rgba(00ff99ee)' }, angle = 45 },
      inactive_border = 'rgba(595959aa)',
    },
    resize_on_border = true,
  },
  input = {
    kb_options = 'grp:alt_caps_toggle,caps:super',
    numlock_by_default = false,
    repeat_delay = 300,
    repeat_rate = 25,
    follow_mouse = 2,
    float_switch_override_focus = 0,
    sensitivity = 0,
    touchpad = {
      natural_scroll = false,
      disable_while_typing = true,
      scroll_factor = 0.8,
    },
  },
  binds = { workspace_back_and_forth = 1 },
  master = {
    mfact = 0.55,
    new_status = 'master',
    orientation = 'left',
    slave_count_for_center_master = 1,
    center_master_fallback = 'right',
  },
  layers = { layers_hog_keyboard_focus = true },
  misc = {
    allow_session_lock_restore = true,
    initial_workspace_tracking = 1,
    mouse_move_enables_dpms = true,
    key_press_enables_dpms = false,
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    enable_swallow = true,
    vrr = 2,
    enable_anr_dialog = true,
    focus_on_activate = true,
    on_focus_under_fullscreen = 1,
    anr_missed_pings = 15,
  },
  decoration = { rounding = 5 },
  ecosystem = {
    no_donation_nag = true,
    no_update_news = true,
  },
  cursor = {
    sync_gsettings_theme = true,
    no_hardware_cursors = 2,
    enable_hyprcursor = true,
    warp_on_change_workspace = 0,
    no_warps = true,
  },
  render = { direct_scanout = 0 },
})

hl.curve('easeOutCubic', { type = 'bezier', points = { { 0.33, 1 }, { 0.68, 1 } } })
hl.animation({ leaf = 'workspaces', enabled = true, speed = 3, bezier = 'easeOutCubic' })
hl.animation({ leaf = 'windows', enabled = true, speed = 3, bezier = 'easeOutCubic' })

hl.monitor({ output = 'desc:' .. LG, mode = '3440x1440@75.05', position = '0x0', scale = 1, supports_wide_color = -1 })
hl.monitor({ output = '', mode = 'preferred', position = 'auto', scale = 1 })

for i = 1, 5 do
  hl.workspace_rule({ workspace = tostring(i), persistent = true })
end
hl.workspace_rule({ workspace = 'special:minimized', gaps_out = 100 })

hl.workspace_rule({ workspace = 'm[desc:LG]', layout = 'master', layout_opts = { orientation = 'center' } })

-- Implementation of the layout cycle on SUPER+o.
local NEXT = { left = 'center', center = 'monocle', monocle = 'left' }
local layout_of = {}

local function on_lg(ws)
  local mon = ws.monitor
  return mon ~= nil and mon.description ~= nil and mon.description:find(LG, 1, true) ~= nil
end

local function cycle_layout()
  local ws = hl.get_active_workspace()
  if not ws or not hl.get_active_window() then
    return
  end
  local nxt = NEXT[layout_of[ws.name] or (on_lg(ws) and 'center' or 'left')]
  layout_of[ws.name] = nxt
  if nxt == 'monocle' then
    hl.dispatch(hl.dsp.window.fullscreen({ mode = 'maximized', action = 'set' }))
  else
    hl.dispatch(hl.dsp.layout('orientation' .. nxt))
  end
end

local SCRATCHPADS = {
  term = { class = 'kitty-term', cmd = 'kitty --class kitty-term' },
  filemanager = { class = 'org.gnome.Nautilus', cmd = 'nautilus' },
  pw = { class = 'bitwarden', cmd = 'bitwarden' },
  slack = { class = 'Slack', cmd = 'slack' },
  whatsapp = { class = 'com.github.dagmoller.whatsapp-electron', cmd = 'whatsapp-electron' },
  ente = { class = 'io.ente.auth', cmd = 'enteauth' },
  tuta = { class = 'tutanota-desktop', cmd = 'tutanota-desktop' },
  tailscale = { class = 'dev.deedles.Trayscale', cmd = 'trayscale' },
  claude = { class = 'com.anthropic.Claude', cmd = 'claude-desktop' },
  music = { class = 'tauonmb', cmd = 'tauon' },
}

local function scratchpad_rules(silent)
  for name, sp in pairs(SCRATCHPADS) do
    hl.window_rule({
      name = 'scratchpad-' .. name,
      match = { class = sp.class },
      workspace = 'special:' .. name .. silent,
      float = true,
      size = { 'monitor_w * 0.7', 'monitor_h * 0.7' },
      center = true,
      suppress_event = 'maximize',
    })
  end
end
scratchpad_rules('')

-- Start login apps hidden for the first 30 seconds.
hl.on('hyprland.start', function()
  scratchpad_rules(' silent')
  hl.timer(function()
    scratchpad_rules('')
  end, { timeout = 30000, type = 'oneshot' })
end)

-- Start the scratchpad app on first toggle.
hl.on('workspace.created', function(ws)
  if not ws.is_empty or not ws.special then
    return
  end
  local sp = SCRATCHPADS[(ws.name:gsub('^special:', ''))]
  if sp then
    hl.exec_cmd(sp.cmd)
  end
end)

-- Focus windows that ask for focus.
hl.on('window.urgent', function(w)
  hl.dispatch(hl.dsp.focus({ window = w }))
end)

-- Move windows opened from a scratchpad to the normal workspace.
hl.on('window.open', function(w)
  local ws = w and w.workspace
  if not ws or not ws.special or not w.class then
    return
  end
  local sp = SCRATCHPADS[(ws.name:gsub('^special:', ''))]
  if not sp or w.class == sp.class or w.class:find('^xdg%-desktop%-portal') then
    return
  end
  local base = hl.get_active_workspace()
  if base then
    hl.dispatch(hl.dsp.window.move({ window = w, workspace = tostring(base.id), follow = false }))
  end
end)

-- Open VLC on the normal workspace and keep its video running when hidden.
hl.window_rule({ match = { class = 'vlc' }, workspace = 'r+0', render_unfocused = true })

-- Hide the screen sharing popup.
hl.window_rule({ match = { title = '.* is sharing (your screen|a window).*' }, workspace = 'special:hidden silent' })

-- Implementation of the window stash.
local STASH = 'minimized'

local function origin_of(w)
  for _, t in ipairs(w.tags or {}) do
    local id = t:match('^stash_from_(%d+)%*?$')
    if id then
      return id
    end
  end
end

local function unstash(w, ws)
  local origin = origin_of(w)
  if origin then
    hl.dispatch(hl.dsp.window.tag({ window = w, tag = '-stash_from_' .. origin }))
  end
  hl.dispatch(hl.dsp.window.move({ window = w, workspace = ws }))
  local cur = hl.get_active_special_workspace()
  if cur and cur.name == 'special:' .. STASH then
    hl.dispatch(hl.dsp.workspace.toggle_special(STASH))
  end
end

local function stash_toggle()
  local w = hl.get_active_window()
  if not w or not w.workspace then
    return
  end
  if w.workspace.name == 'special:' .. STASH then
    unstash(w, tostring(hl.get_active_workspace().id))
  elseif not w.workspace.special then
    hl.dispatch(hl.dsp.window.tag({ window = w, tag = '+stash_from_' .. w.workspace.id }))
    hl.dispatch(hl.dsp.window.move({ window = w, workspace = 'special:' .. STASH, follow = false }))
  end
end

local function restore_to_origin()
  local w = hl.get_active_window()
  if not w or not w.workspace or w.workspace.name ~= 'special:' .. STASH then
    return
  end
  local origin = origin_of(w)
  if origin then
    unstash(w, origin)
  else
    stash_toggle()
  end
end

local exec = hl.dsp.exec_cmd

require('shared-keybinds')
hl.bind('SUPER + slash', exec('dms ipc call keybinds toggle hyprland'), { description = 'Keybind cheatsheet' })

for i = 1, 5 do
  local n = tostring(i)
  hl.bind('SUPER + ' .. n, hl.dsp.focus({ workspace = n }), { description = 'Go to workspace' })
  hl.bind('SUPER + SHIFT + ' .. n, hl.dsp.window.move({ workspace = n }), { description = 'Move window to workspace' })
  hl.bind(
    'SUPER + CTRL + ' .. n,
    hl.dsp.window.move({ workspace = n, follow = false }),
    { description = 'Send window to workspace (stay)' }
  )
end

hl.bind('SUPER + M', hl.dsp.layout('focusmaster'), { description = 'Focus master' })
hl.bind('SUPER + Return', hl.dsp.layout('swapwithmaster master'), { description = 'Swap with master' })
hl.bind('SUPER + SHIFT + R', hl.dsp.layout('rollnext'), { description = 'Roll windows forward' })
hl.bind('SUPER + ALT + R', hl.dsp.layout('rollprev'), { description = 'Roll windows back' })
hl.bind('SUPER + ALT + I', hl.dsp.layout('addmaster'), { description = 'Add master' })
hl.bind('SUPER + ALT + D', hl.dsp.layout('removemaster'), { description = 'Remove master' })
hl.bind('SUPER + CTRL + L', hl.dsp.layout('mfact +0.02'), { description = 'Grow master' })
hl.bind('SUPER + CTRL + H', hl.dsp.layout('mfact -0.02'), { description = 'Shrink master' })
hl.bind('SUPER + O', cycle_layout, { description = 'Cycle layout' })

hl.bind('SUPER + C', hl.dsp.window.close(), { description = 'Close window' })
hl.bind('SUPER + F', hl.dsp.window.fullscreen(), { description = 'Fullscreen' })
hl.bind('SUPER + SHIFT + F', hl.dsp.window.float(), { description = 'Toggle floating' })
hl.bind('SUPER + X', hl.dsp.focus({ last = true }), { description = 'Focus last window' })
hl.bind('SUPER + U', hl.dsp.focus({ urgent_or_last = true }), { description = 'Focus urgent window' })
hl.bind('ALT + Tab', hl.dsp.window.cycle_next(), { description = 'Cycle windows' })

local dirs = { h = 'left', l = 'right', k = 'up', j = 'down' }
for key, dir in pairs(dirs) do
  hl.bind('SUPER + ' .. key, hl.dsp.focus({ direction = dir }), { description = 'Focus ' .. dir })
  hl.bind('SUPER + SHIFT + ' .. key, hl.dsp.window.move({ direction = dir }), { description = 'Move window ' .. dir })
  hl.bind('SUPER + ALT + ' .. key, hl.dsp.window.swap({ direction = dir }), { description = 'Swap window ' .. dir })
end
hl.bind(
  'SUPER + CTRL + K',
  hl.dsp.window.resize({ x = 0, y = -10, relative = true }),
  { description = 'Shrink window height' }
)
hl.bind(
  'SUPER + CTRL + J',
  hl.dsp.window.resize({ x = 0, y = 10, relative = true }),
  { description = 'Grow window height' }
)

hl.bind('SUPER + Z', hl.dsp.focus({ workspace = 'previous' }), { description = 'Previous workspace' })

local INSTALLED = require('installed')
if INSTALLED['kitty'] then
  hl.bind('SUPER + grave', hl.dsp.workspace.toggle_special('term'), { description = 'Scratchpad: terminal' })
end
if INSTALLED['nautilus'] then
  hl.bind('SUPER + T', hl.dsp.workspace.toggle_special('filemanager'), { description = 'Scratchpad: files' })
end
if INSTALLED['bitwarden-desktop'] then
  hl.bind('SUPER + SHIFT + O', hl.dsp.workspace.toggle_special('pw'), { description = 'Scratchpad: Bitwarden' })
end
if INSTALLED['whatsapp'] then
  hl.bind('SUPER + SHIFT + W', hl.dsp.workspace.toggle_special('whatsapp'), { description = 'Scratchpad: WhatsApp' })
end
if INSTALLED['ente-auth'] then
  hl.bind('SUPER + SHIFT + E', hl.dsp.workspace.toggle_special('ente'), { description = 'Scratchpad: Ente Auth' })
end
if INSTALLED['tutanota-desktop'] then
  hl.bind('SUPER + SHIFT + M', hl.dsp.workspace.toggle_special('tuta'), { description = 'Scratchpad: Tuta' })
end
if INSTALLED['trayscale'] then
  hl.bind('SUPER + SHIFT + T', hl.dsp.workspace.toggle_special('tailscale'), { description = 'Scratchpad: Tailscale' })
end
if INSTALLED['claude-desktop'] then
  hl.bind('SUPER + SHIFT + A', hl.dsp.workspace.toggle_special('claude'), { description = 'Scratchpad: Claude' })
end
if INSTALLED['tauon'] then
  hl.bind('SUPER + SHIFT + S', hl.dsp.workspace.toggle_special('music'), { description = 'Scratchpad: Tauon' })
end
hl.bind('SUPER + N', stash_toggle, { description = 'Stash / unstash window' })
hl.bind('SUPER + SHIFT + N', hl.dsp.workspace.toggle_special(STASH), { description = 'Show stash' })
hl.bind('SUPER + SHIFT + U', restore_to_origin, { description = 'Restore window to origin' })

hl.bind('SUPER + P', exec('grimblast --notify copysave screen'), { description = 'Screenshot: full screen' })
hl.bind('SUPER + CTRL + P', exec('grimblast --notify copysave area'), { description = 'Screenshot: area' })
hl.bind(
  'SUPER + ALT + P',
  exec(
    'mkdir -p "$HOME/Pictures/Screenshots"; FILE=$(mktemp /tmp/screenshot-XXXXXX.png); '
      .. 'grimblast --freeze save area "$FILE" && satty --filename "$FILE" '
      .. '--output-filename "$HOME/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png"; rm -f "$FILE"'
  ),
  { description = 'Screenshot: annotate area' }
)

hl.bind('SUPER + SHIFT + C', hl.dsp.reload_config(), { description = 'Reload config' })
hl.bind('SUPER + SHIFT + Q', exec('uwsm stop'), { description = 'Quit session' })

hl.bind('SUPER + mouse:272', hl.dsp.window.drag(), { mouse = true, description = 'Drag window' })
hl.bind('SUPER + mouse:273', hl.dsp.window.resize(), { mouse = true, description = 'Resize window' })
