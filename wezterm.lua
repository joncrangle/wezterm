-- NOTE:
-- My Wezterm config file
-- ██╗    ██╗███████╗███████╗████████╗███████╗██████╗ ███╗   ███╗
-- ██║    ██║██╔════╝╚══███╔╝╚══██╔══╝██╔════╝██╔══██╗████╗ ████║
-- ██║ █╗ ██║█████╗    ███╔╝    ██║   █████╗  ██████╔╝██╔████╔██║
-- ██║███╗██║██╔══╝   ███╔╝     ██║   ██╔══╝  ██╔══██╗██║╚██╔╝██║
-- ╚███╔███╔╝███████╗███████╗   ██║   ███████╗██║  ██║██║ ╚═╝ ██║
--  ╚══╝╚══╝ ╚══════╝╚══════╝   ╚═╝   ╚══════╝╚═╝  ╚═╝╚═╝     ╚═╝
-- A GPU-accelerated cross-platform terminal emulator
-- https://wezfurlong.org/wezterm/

local wezterm = require 'wezterm' --[[@as Wezterm]]
local config = wezterm.config_builder() ---@class Config

local plugins = {
  ---@type Resurrect
  resurrect = wezterm.plugin.require 'https://github.com/joncrangle/resurrect.wezterm',
  ---@type SWS
  workspace_switcher = wezterm.plugin.require 'https://github.com/MLFlexer/smart_workspace_switcher.wezterm',
  ---@type SmartSplitsWezterm
  smart_splits = wezterm.plugin.require 'https://github.com/smart-splits-nvim/backend-wezterm',
  smart_ssh = wezterm.plugin.require 'https://github.com/DavidRR-F/smart_ssh.wezterm',
}

-- Modules
if not wezterm.target_triple:find 'windows' then
  config.enable_kitty_keyboard = true
  pcall(wezterm.plugin.update_all)
  require('podman').apply_to_config(config)
end
require('keys').apply_to_config(config, plugins)
require('links').apply_to_config(config)
require('mouse').apply_to_config(config)
require('tabline').apply_to_config(config)
require('tabline').tabline()
plugins.smart_splits.apply_to_config(config)

-- Graphics config
config.front_end = 'WebGpu'
config.cursor_blink_ease_in = 'Constant'
config.cursor_blink_ease_out = 'Constant'
config.enable_kitty_graphics = true
config.max_fps = 120

--  Colour scheme and UI
config.adjust_window_size_when_changing_font_size = false
local scheme = wezterm.color.get_builtin_schemes()['Catppuccin Mocha']
scheme.tab_bar.background = 'rgba(0, 0, 0, 0)'
config.color_scheme = 'Catppuccin Mocha'
local modal_bg_color = 'rgba(26, 27, 38, 0.92)'
local modal_fg_color = '#a9b1d6'
config.command_palette_bg_color = modal_bg_color
config.command_palette_fg_color = modal_fg_color
config.char_select_bg_color = modal_bg_color
config.char_select_fg_color = modal_fg_color
config.color_schemes = {
  ['Catppuccin Mocha'] = scheme,
}
config.cursor_thickness = 2
config.default_cursor_style = 'BlinkingBar'
config.force_reverse_video_cursor = true
config.hide_tab_bar_if_only_one_tab = true
config.inactive_pane_hsb = {
  saturation = 0.7,
  brightness = 0.4,
  hue = 1,
}
config.scrollback_lines = 5000
config.underline_thickness = 3
config.underline_position = -6
config.warn_about_missing_glyphs = false
config.window_close_confirmation = 'NeverPrompt'
config.window_padding = { left = 2, right = 0, top = 3, bottom = 0 }

local font_size
local primary_font = 'TX-02'
local secondary_font = 'IosevkaTerm Nerd Font'
-- Windows, MacOS and Linux
if wezterm.target_triple:find 'windows' then
  config.default_prog = { 'pwsh.exe', '-NoLogo' }
  config.window_background_opacity = 0
  config.window_decorations = 'RESIZE'
  config.win32_system_backdrop = 'Mica'
  font_size = 12
elseif wezterm.target_triple:find 'linux' then
  config.window_decorations = 'NONE'
  config.enable_wayland = true
  config.webgpu_power_preference = 'LowPower'
  config.window_background_opacity = 0.8
  font_size = 14
  secondary_font = 'Iosevka Term'
else
  config.default_prog = { '/opt/homebrew/bin/zsh', '-l' }
  config.macos_window_background_blur = 20
  config.window_background_opacity = 0.75
  config.window_decorations = 'RESIZE'
  font_size = 16
end

config.font_size = font_size
config.command_palette_font_size = font_size
config.char_select_font_size = font_size

-- Fonts
config.font = wezterm.font_with_fallback {
  { family = primary_font, weight = 'Regular', stretch = 'Condensed' },
  { family = secondary_font, weight = 'Regular', harfbuzz_features = { 'ss06' } },
  { family = 'Symbols Nerd Font Mono', weight = 'Regular' },
}
config.font_rules = {
  {
    intensity = 'Bold',
    italic = true,
    font = wezterm.font { family = 'Maple Mono', weight = 'Bold', style = 'Italic' },
  },
  {
    italic = true,
    intensity = 'Half',
    font = wezterm.font { family = 'Maple Mono', weight = 'DemiBold', style = 'Italic' },
  },
  {
    italic = true,
    intensity = 'Normal',
    font = wezterm.font { family = 'Maple Mono', style = 'Italic' },
  },
}

-- Sessions
local is_windows = wezterm.target_triple:find 'windows'
local separator = is_windows and '\\' or '/'
local age_binary = is_windows and (wezterm.home_dir .. [[\AppData\Local\mise\shims\age.exe]])
  or (wezterm.home_dir .. '/.config/.local/share/mise/installs/age/latest/age/age')
plugins.resurrect.state_manager.set_encryption {
  enable = true,
  method = age_binary,
  private_key = wezterm.home_dir .. separator .. '.config' .. separator .. 'key.txt',
  public_key = 'age1pq1cj2xaaskwsw6w5qfsus5mq2qxet6tcdm2hgrr3mzskp4f4tf9us2u6kehxrr4dtvtdsz7fy2dazznu34rjlasq9h7e3w47ttaneyxry85k4l8vwecg7jzaqhl6eu2uwyp2zgh945u08fvvq486m5lvtzjsjrhd8t3yhw2pznejs9gyvn3jfm8frtk4lsaw25x255h423ya3knf2ze9d54c38jqym68yqt0kxqlcdgddcv4rr0pzj7w73ttpzng2fjj0vjc6adjdpj8f8fxrfxcvjjw0v8kg47mj20kmrjg7hfjftk6pxl69k45xt9fk3sn50qhxcx24rqlyzjurz4qsu0ttj3f7mv4p9azpf92upvzzjkz8x9qqnsx7eq4y6yc9zecsqy6hcejuwkuewwqwy3s5vhmqppvmgka9jz2agug349dryacpjg3v2pzhcy2d397n72f7pnlnxw0y4hpytyyhv0zrd48rczr86k4jazhdec5w3n567evtpe6g94yx3kfu0hpmzqwcxt7gk7sv956slr2eyjuslpyzss9rv3q33ftkt4xz4mvccvvxxe2rypk4352x8njwuyxt5lw6hcng6q59uzl9mkucluyw7uj4e065etge5hjm7k0p8lx5hsy927e469tmhsdvxrvg6m9tzmgulaauj3wkx0h68qjqfq63eh4f7uwgtcg9vekk8txqq7xzhn8zcdls4rpxvypvnvpjg3ffkuez2u8gf9f28380wcvjtrv5wdk4grqu4xyzmzrd4ksunxfe552vldk6x44s9ksy45p38q5vltzrdrtr92hgpjm5cya92q6vw2qjju5rtnv9xqf4xnrmyq2srq5cl2sc3vlystpr9ewekpp2lwsg3zperuspxsl4ugrw0yez5s2zz8nngzna5z9scysdkx5tattz6l9z6d69vrtx6jzzhyz34v5u9n8vfw9wzwmrqxm6lzz0yuxdjdmfq2wf457rv8gr0zpqcajzh3fje86vkktfrw5ps5kc29cuya7mc8mnhys6f5kg37g903af6xc4408dcxl4stgvlgvwlhzdq0f9jpmkj22esq99qpz8uqds9rjfnha4qe0l6yr4ndv7wsh9pvudjvavr2cr6vs8g8zmuyw5t3tmswythdyd0svvrvuwkfss8g57874kkvpglfxemp88zua7ffayyplfev5s9nshk5t8wacy3x03g6kg5p27c5hrzfsc8ssau3l9xzh0chcakrddrcvecuu7dtnkfq6skppjqftdyk77yaqwrwmuyv5a4tucj2a8dvqgj3jav8kvu0jjcerhp3ydygefy04yy03qp27st3jmly9ptqzs3lpnffvjmh4n9pkpggfgqz2gsyajzcdz45j6k2axrxf4ycwxazjagdlzva8pp3gurc968z6matc46s86s857653k9cqty3jt57qscn8femp3fsrqkglz07y34cv7g7ef57vur9fy4ysxc2uc0fzpc92uzzkz8emzp0xgqgxshqg6jltneylkzkj5vj7d85gcg2pja9w44r98gt2ju5gtpkcaas7tqscgy6agtzcd2q4evslpcg24t9fcv7u359h6ggawky9g3mz46appxc25ryegjg0nsxssup3pajh98d6dn35w7zllwggvusdjjwzzzdl36fyax9x7q33tnl4f6ayvjxdx997g4rdjnq300zcjdk6melqzhfuegsc4dsuyh6s5yf9n9elafzelh08q725crvu2z59pp6ngrw03hnyrwddfnfv2gywsy6j0k8gph2yrv2jz0l3glqjnyfh4npvsy50r7ualnmt0q5gs2hhw4fkd3ap5gxe4w9z5fh5u6jr72aen8na0xm0gghh4n8ppw68lph3rfclqlq2sgdxmagjja0aehcq85xydkgjnanujuvygt0d0x',
}
plugins.resurrect.state_manager.periodic_save()
plugins.resurrect.state_manager.set_max_nlines(300)

--Workspaces
local workspace_state = plugins.resurrect.workspace_state
plugins.workspace_switcher.workspace_formatter = function(label)
  return wezterm.format {
    { Attribute = { Italic = true, Underline = 'None' } },
    { Foreground = { Color = scheme.ansi[3] } },
    { Background = { Color = scheme.background } },
    { Text = '󱂬 : ' .. label },
  }
end

local function basename(s)
  return string.gsub(s, '(.*[/\\])(.*)', '%2')
end

local resurrect_event_listeners = {
  'resurrect.error',
  'resurrect.file_io.write_state.finished',
  'resurrect.state_manager.delete_state.finished',
  'resurrect.workspace_state.restore_workspace.finished',
  'resurrect.window_state.restore_window.finished',
  'resurrect.tab_state.restore_tab.finished',
}
local is_periodic_save = false
wezterm.on('resurrect.state_manager.periodic_save.start', function()
  is_periodic_save = true
end)
wezterm.on('resurrect.state_manager.periodic_save.finished', function()
  is_periodic_save = false
end)
for _, event in ipairs(resurrect_event_listeners) do
  wezterm.on(event, function(...)
    if event == 'resurrect.file_io.write_state.finished' and is_periodic_save then
      return
    end
    local args = { ... }
    local msg = event
    for _, v in ipairs(args) do
      msg = msg .. ' ' .. tostring(v)
    end
    local window = wezterm.gui.gui_windows()[1]
    if window then
      window:toast_notification('Wezterm - resurrect', msg, nil, 4000)
    end
  end)
end

---@diagnostic disable-next-line: unused-local
wezterm.on('smart_workspace_switcher.workspace_switcher.created', function(window, path, label)
  window:gui_window():set_right_status(wezterm.format {
    { Attribute = { Intensity = 'Bold', Underline = 'None' } },
    { Foreground = { Color = scheme.ansi[5] } },
    { Text = basename(path) .. '  ' },
  })
  workspace_state.restore_workspace(plugins.resurrect.state_manager.load_state(label, 'workspace'), {
    window = window,
    relative = true,
    restore_text = true,
    on_pane_restore = plugins.resurrect.tab_state.default_on_pane_restore,
  })
end)

---@diagnostic disable-next-line: unused-local
wezterm.on('smart_workspace_switcher.workspace_switcher.chosen', function(window, path, label)
  window:gui_window():set_right_status(wezterm.format {
    { Attribute = { Intensity = 'Bold', Underline = 'None' } },
    { Foreground = { Color = scheme.ansi[5] } },
    { Text = basename(path) .. '  ' },
  })
end)

---@diagnostic disable-next-line: unused-local
wezterm.on('smart_workspace_switcher.workspace_switcher.selected', function(window, path, label)
  plugins.resurrect.state_manager.save_state(workspace_state.get_workspace_state())
end)

-- Smart SSH
---@diagnostic disable-next-line: inject-field
plugins.smart_ssh.formatter = function(icon, name)
  return wezterm.format {
    { Foreground = { Color = scheme.ansi[5] } },
    { Background = { Color = scheme.background } },
    { Text = icon .. ' ' .. name },
  }
end

---@diagnostic disable-next-line: unused-local
wezterm.on('augment-command-palette', function(window, pane)
  return {
    {
      brief = 'Window | Workspace: Switch Workspace',
      icon = 'md_briefcase_arrow_up_down',
      action = plugins.workspace_switcher.switch_workspace(),
    },
    {
      brief = 'Window | Workspace: Rename Workspace',
      icon = 'md_briefcase_edit',
      action = wezterm.action.PromptInputLine {
        description = 'Enter new name for workspace',
        ---@diagnostic disable-next-line: unused-local, redefined-local
        action = wezterm.action_callback(function(window, pane, line)
          if line then
            wezterm.mux.rename_workspace(wezterm.mux.get_active_workspace(), line)
          end
        end),
      },
    },
    {
      brief = 'Window | Workspace: Rename Window',
      icon = 'cod_window',
      action = wezterm.action.PromptInputLine {
        description = 'Enter new name for window',
        ---@diagnostic disable-next-line: unused-local, redefined-local
        action = wezterm.action_callback(function(window, pane, line)
          if line then
            ---@diagnostic disable-next-line: redundant-parameter
            window:mux_window():set_title(line)
          end
        end),
      },
    },
  }
end)

return config
