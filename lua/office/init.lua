local M = {}

local default_config = {
  commands = {
    doc = { "antiword", "-i", "1", "-s", "-f", "%" },
    docx = { "pandoc", "-f", "docx", "-t", "plain", "%" },
    pdf = { "pdftotext", "-nopgbrk", "-layout", "-eol", "unix", "%", "-" },
    xls = { "xls2csv", "%" },
    xlsx = { "xlsx2csv", "%", "-" },
  },
  set_filetype = { xls = "csv", xlsx = "csv" },
  buffer_options = {
    wrap = true,
    list = false,
    readonly = true,
  },
}

local config = vim.deepcopy(default_config)

local function resolve_command(cmd, filepath)
  local resolved = {}
  for _, part in ipairs(cmd) do
    table.insert(resolved, part == "%" and filepath or part)
  end
  return resolved
end

local function run_command(cmd)
  if vim.system then
    local result = vim.system(cmd, { text = true }):wait()
    return result.code, result.stdout or "", result.stderr or ""
  end

  local escaped = {}
  for _, part in ipairs(cmd) do
    table.insert(escaped, vim.fn.shellescape(part))
  end
  local output = vim.fn.system(table.concat(escaped, " "))
  return vim.v.shell_error, output, ""
end

local function notify(msg, level)
  vim.notify("[office.vim] " .. msg, level or vim.log.levels.INFO)
end

function M.setup(opts)
  config = vim.tbl_deep_extend("force", default_config, opts or {})
end

---Convert the current buffer with the configured tool.
---@param bufnr integer
---@param kind 'doc'|'docx'|'pdf'|'xls'|'xlsx'
function M.view(bufnr, kind)
  local cmd = config.commands[kind]
  if not cmd then
    notify(string.format("no command configured for %s", kind), vim.log.levels.WARN)
    return
  end

  local filepath = vim.api.nvim_buf_get_name(bufnr)
  if filepath == "" then
    notify("no filepath available for conversion", vim.log.levels.WARN)
    return
  end

  if vim.fn.executable(cmd[1]) == 0 then
    notify(string.format("missing dependency for %s: %s", kind, cmd[1]), vim.log.levels.ERROR)
    return
  end

  local resolved = resolve_command(cmd, filepath)
  local code, stdout, stderr = run_command(resolved)
  if code ~= 0 then
    notify(string.format("failed to convert %s (%s)", kind, stderr ~= "" and stderr or "exit " .. code),
      vim.log.levels.ERROR)
    return
  end

  local lines = vim.split(stdout, "\n", { plain = true })
  local ft = config.set_filetype[kind]

  vim.bo[bufnr].modifiable = true
  vim.bo[bufnr].readonly = false
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
  if ft then
    vim.bo[bufnr].filetype = ft
  end

  local opts = config.buffer_options
  for key, value in pairs(opts) do
    vim.bo[bufnr][key] = value
  end

  vim.bo[bufnr].modified = false
  vim.bo[bufnr].modifiable = false
end

function M.view_current(kind)
  return M.view(vim.api.nvim_get_current_buf(), kind)
end

return M
