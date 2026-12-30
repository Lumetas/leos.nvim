-- Новогодняя анимация статусбара для leos.nvim
local palette = require("leos.palette")

local M = {}

local uv = vim.uv or vim.loop

local INTERVAL = 80 -- мс между кадрами
local BASE_SPEED = 0.035 -- базовая скорость переливания (умножается на xmasSpeed)
local SEGMENTS = 5 -- количество анимированных групп LeosXmas1..N
local SPREAD = 0.9 -- сдвиг фазы между сегментами (волна слева направо)

-- Мягкая праздничная гирлянда в тон палитре leos:
-- роза -> золото -> снежный блик -> мята -> снежный блик -> лёд -> снежный блик -> лаванда
local XMAS_COLORS = {
  palette.bright_red, -- тёплый розово-красный
  palette.bright_yellow, -- золотистый
  "#F4F2FF", -- снежный блик
  palette.bright_green, -- мятно-зелёный
  "#F4F2FF", -- снежный блик
  palette.bright_blue, -- ледяной синий
  "#F4F2FF", -- снежный блик
  palette.bright_purple, -- фиалковый
}

local function hex_to_rgb(hex)
  return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
end

local function rgb_to_hex(r, g, b)
  return string.format("#%02X%02X%02X", math.floor(r + 0.5), math.floor(g + 0.5), math.floor(b + 0.5))
end

local function lerp_color(c1, c2, t)
  local r1, g1, b1 = hex_to_rgb(c1)
  local r2, g2, b2 = hex_to_rgb(c2)
  return rgb_to_hex(r1 + (r2 - r1) * t, g1 + (g2 - g1) * t, b1 + (b2 - b1) * t)
end

local function wave_color(colors, pos)
  local n = #colors
  local i = math.floor(pos) % n
  local frac = pos - math.floor(pos)
  return lerp_color(colors[i + 1], colors[((i + 1) % n) + 1], frac)
end

-- Лёгкое мерцание (как огоньки гирлянды)
local function twinkle(hex, amount)
  local r, g, b = hex_to_rgb(hex)
  local k = 1 - amount
  return rgb_to_hex(r * k + 255 * amount, g * k + 255 * amount, b * k + 255 * amount)
end

local timer = nil
local phase = 0
local speed = 1

local function apply_frame()
  -- Тёмный фон в тон теме, чтобы бар не выглядел яркой «светофорной» полосой
  local bg = palette.dark1
  local bg_nc = palette.dark2

  local shimmer = 0.04 + 0.04 * math.sin(phase * math.pi * 2 * 0.7)
  local fg_main = twinkle(wave_color(XMAS_COLORS, phase), shimmer)
  vim.api.nvim_set_hl(0, "StatusLine", { bg = bg, fg = fg_main, bold = true, reverse = false })

  local fg_nc = wave_color(XMAS_COLORS, phase + 1.7)
  vim.api.nvim_set_hl(0, "StatusLineNC", { bg = bg_nc, fg = fg_nc, reverse = false })

  -- Посегментные группы: фон тёмный, цвет текста плавной волной бежит слева направо
  for i = 1, SEGMENTS do
    local c = wave_color(XMAS_COLORS, phase + (i - 1) * SPREAD)
    local glow = 0.04 + 0.04 * math.sin(phase * math.pi * 2 * 0.7 + (i - 1) * 0.8)
    vim.api.nvim_set_hl(0, "LeosXmas" .. i, {
      bg = bg,
      fg = twinkle(c, glow),
      bold = true,
      reverse = false,
    })
  end

  vim.cmd("redrawstatus")
end

local function stop_timer()
  if timer then
    timer:stop()
    timer:close()
    timer = nil
  end
end

function M.stop()
  stop_timer()
  if vim.api.nvim_del_augroup_by_name then
    pcall(vim.api.nvim_del_augroup_by_name, "LeosXmas")
  end
end

--- @param enabled boolean?
--- @param xmas_speed number?
function M.start(enabled, xmas_speed)
  M.stop()

  if not enabled then
    return
  end

  speed = tonumber(xmas_speed) or 1
  if speed < 0.1 then
    speed = 0.1
  elseif speed > 10 then
    speed = 10
  end

  local group = vim.api.nvim_create_augroup("LeosXmas", { clear = true })

  -- Останавливаем анимацию, если тему переключили на другую
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      if vim.g.colors_name ~= "leos" then
        M.stop()
      end
    end,
  })

  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = stop_timer,
  })

  phase = 0
  apply_frame()

  timer = uv.new_timer()
  timer:start(INTERVAL, INTERVAL, vim.schedule_wrap(function()
    phase = (phase + BASE_SPEED * speed) % 1000
    apply_frame()
  end))
end

return M
