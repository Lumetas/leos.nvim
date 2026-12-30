local palette = require("leos.palette")
local leos = require("leos")

local theme = {
  normal = {
    a = { bg = palette.light0, fg = palette.dark0, gui = "bold" },
    b = { bg = palette.dark1, fg = palette.bright_aqua },
    c = { bg = palette.dark1, fg = palette.bright_aqua },
  },
  insert = {
    a = { bg = palette.dark3, fg = palette.bright_aqua, gui = "bold" },
    b = { bg = palette.dark1, fg = palette.bright_aqua },
    c = { bg = palette.dark1, fg = palette.light0 },
  },
  visual = {
    a = { bg = palette.bright_red, fg = palette.dark0, gui = "bold" },
    b = { bg = palette.dark1, fg = palette.bright_aqua },
    c = { bg = palette.dark1, fg = palette.bright_aqua },
  },
  replace = {
    a = { bg = palette.neutral_green, fg = palette.dark0, gui = "bold" },
    b = { bg = palette.dark1, fg = palette.bright_aqua },
    c = { bg = palette.dark1, fg = palette.bright_aqua },
  },
  command = {
    a = { bg = palette.bright_aqua, fg = palette.dark0, gui = "bold" },
    b = { bg = palette.dark1, fg = palette.bright_aqua },
    c = { bg = palette.dark1, fg = palette.bright_aqua },
  },
  inactive = {
    a = { bg = palette.dark2, fg = palette.light3, gui = "bold" },
    b = { bg = palette.dark1, fg = palette.light3 },
    c = { bg = palette.dark1, fg = palette.light3 },
  },
}

if leos.config and leos.config.enableXmas then
  theme.normal.a = { bg = palette.dark1, fg = palette.bright_red, gui = "bold" }
  theme.insert.a = { bg = palette.dark1, fg = palette.bright_green, gui = "bold" }
  theme.visual.a = { bg = palette.dark1, fg = palette.bright_yellow, gui = "bold" }
  theme.replace.a = { bg = palette.dark1, fg = palette.bright_blue, gui = "bold" }
  theme.command.a = { bg = palette.dark1, fg = "#F4F2FF", gui = "bold" }
  for _, mode in ipairs({ "normal", "insert", "visual", "replace", "command" }) do
    theme[mode].b = { bg = palette.dark1, fg = palette.light1 }
    theme[mode].c = { bg = palette.dark2, fg = palette.light2 }
  end
end

return theme
