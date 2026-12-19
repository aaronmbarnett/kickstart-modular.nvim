local function get_attached_clients()
  local names = {}
  for _, client in ipairs(vim.lsp.get_clients { bufnr = 0 }) do
    table.insert(names, client.name)
  end

  -- Standalone tools can be active without an LSP client.
  local lint = package.loaded.lint
  if lint then
    vim.list_extend(names, lint.linters_by_ft[vim.bo.filetype] or {})
  end
  vim.list_extend(names, require('conform').list_formatters_for_buffer(0))

  if #names == 0 then
    return 'No client active'
  end
  return '[' .. table.concat(vim.list.unique(names), ', ') .. ']'
end

return {
  {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons', 'stevearc/conform.nvim' },

    config = function()
      local attached_clients = {
        get_attached_clients,
        color = {
          gui = 'bold',
        },
      }
      require('lualine').setup {
        options = {
          globalstatus = false,
        },
        sections = {
          lualine_x = {
            'diagnostics',
            attached_clients,
            'encoding',
            'filetype',
          },
          --[[Some other sections here...]]
        },
      }
    end,
  },
}
