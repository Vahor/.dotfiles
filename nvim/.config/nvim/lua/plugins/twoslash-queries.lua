return {
  'marilari88/twoslash-queries.nvim',
  setup = {
    multi_line = true, -- print types in multi-line mode
    is_enabled = false,
    highlight = 'Type', -- highlight group for virtual text
  },
  config = function()
    vim.lsp.config('tsc', {
      on_attach = function(client, bufnr)
        require('twoslash-queries').attach(client, bufnr)
      end,
    })
  end,
}
