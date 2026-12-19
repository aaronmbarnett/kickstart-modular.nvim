return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      local ts = require 'nvim-treesitter'
      local defaults = {
        'bash',
        'c',
        'css',
        'diff',
        'html',
        'javascript',
        'json',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'svelte',
        'typescript',
        'vim',
        'vimdoc',
      }
      local initial_install = ts.install(defaults)
      local available = ts.get_available()
      vim.treesitter.language.register('robots_txt', 'robots')

      local function attach(buf, lang)
        vim.treesitter.start(buf, lang)
        if lang == 'ruby' then
          -- Ruby's native indentation relies on Vim syntax highlighting.
          vim.bo[buf].syntax = 'ON'
        elseif vim.treesitter.query.get(lang, 'indents') then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('kickstart-treesitter', { clear = true }),
        callback = function(event)
          local buf = event.buf
          local lang = vim.treesitter.language.get_lang(event.match)
          if not lang then
            return
          end
          if vim.treesitter.language.add(lang) then
            return attach(buf, lang)
          end

          -- Install missing parsers on first use without blocking the editor.
          if vim.bo[buf].buftype ~= '' or not vim.list_contains(available, lang) then
            return
          end
          local task = vim.list_contains(defaults, lang) and initial_install or ts.install { lang }
          task:await(vim.schedule_wrap(function()
            if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == event.match and vim.treesitter.language.add(lang) then
              attach(buf, lang)
            end
          end))
        end,
      })
    end,
  },
}
-- vim: ts=2 sts=2 sw=2 et
