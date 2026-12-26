-- Noice: Enhanced UI for messages, cmdline, and popups
local ok, noice = pcall(require, "noice")
if not ok then
  return
end

noice.setup({
  cmdline = {
    format = {
      cmdline = { pattern = "^:", icon = "", lang = "vim" },
      search_down = { kind = "search", pattern = "^/", icon = " ", lang = "regex" },
      search_up = { kind = "search", pattern = "^%?", icon = " ", lang = "regex" },
    },
  },
  lsp = {
    progress = { enabled = true },
    override = {
      ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
      ["vim.lsp.util.stylize_markdown"] = true,
      ["cmp.entry.get_documentation"] = true,
    },
  },
  messages = {
    view = "notify",
    view_error = "notify",
    view_warn = "notify",
    view_search = false,
  },
  presets = {
    bottom_search = true,
    command_palette = true,
    long_message_to_split = true,
    lsp_doc_border = true,
  },
  views = {
    -- "recording @x": a popup has no timeout, so it stays up until the recording stops
    recording = {
      backend = "popup",
      relative = "editor",
      enter = false,
      focusable = false,
      zindex = 70,
      position = { row = 1, col = "50%" },
      size = { width = "auto", height = "auto" },
      border = { style = "rounded", padding = { 0, 2 } },
      win_options = {
        winbar = "",
        foldenable = false,
        winhighlight = "Normal:RecordingMacro,FloatBorder:RecordingMacro",
      },
    },
    cmdline_popup = {
      border = {
        style = "rounded",
      },
      position = {
        row = "30%",
        col = "50%",
      },
      size = {
        width = 60,
        height = "auto",
      },
      win_options = {
        -- Keep the cmdline popup fully opaque so buffer text does not bleed through
        winblend = 0,
        winhighlight = "Normal:NoiceCmdlinePopup,FloatBorder:NoiceCmdlinePopupBorder",
      },
    },
    popupmenu = {
      relative = "editor",
      position = {
        row = "40%",
        col = "50%",
      },
      size = {
        width = 60,
        height = 10,
      },
      border = {
        style = "rounded",
      },
      win_options = {
        winblend = 10,
      },
    },
  },
  routes = {
    -- Noice's default routes skip every showmode message; keep the macro one. A forgotten
    -- recording also switches which-key off, so it must be visible.
    {
      view = "recording",
      filter = { event = "msg_showmode", find = "recording @" },
    },
    {
      filter = {
        event = "msg_show",
        kind = "",
        find = "written",
      },
      opts = { skip = true },
    },
  },
})

-- Ensure the cmdline popup has a solid, opaque background so buffer text does
-- not bleed through. Applied on ColorScheme so it survives theme reloads.
local function set_noice_cmdline_hl()
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local bg = normal and normal.bg
  if not bg then
    return
  end
  local border = vim.api.nvim_get_hl(0, { name = "FloatBorder", link = false })
  local border_fg = (border and border.fg) or normal.fg
  vim.api.nvim_set_hl(0, "NoiceCmdlinePopup", { bg = bg, fg = normal.fg })
  vim.api.nvim_set_hl(0, "NoiceCmdlinePopupBorder", { bg = bg, fg = border_fg })
  vim.api.nvim_set_hl(0, "NormalFloat", { bg = bg, fg = normal.fg })
  vim.api.nvim_set_hl(0, "FloatBorder", { bg = bg, fg = border_fg })
end

-- Red marker for a running macro recording: the popup above and lualine's REC component
local function set_recording_hl()
  vim.api.nvim_set_hl(0, "RecordingMacro", { fg = "#FFFFFF", bg = "#D70000", bold = true })
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("NoiceCmdlineOpaque", { clear = true }),
  callback = function()
    set_noice_cmdline_hl()
    set_recording_hl()
  end,
})

-- Apply immediately in case the colorscheme is already loaded.
set_noice_cmdline_hl()
set_recording_hl()
