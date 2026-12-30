-- This will run last in the setup process.
-- This is just pure lua so anything that doesn't
-- fit in the normal config locations above can go here

-- Nvim 0.12 ships `:lsp`, so nvim-lspconfig stops defining its :Lsp* commands.
-- Bring the familiar names back as thin aliases.
local function client_names(arg)
  return vim
    .iter(vim.lsp.get_clients())
    :map(function(c) return c.name end)
    :filter(function(name) return vim.startswith(name, arg) end)
    :totable()
end

for name, sub in pairs { LspRestart = "restart", LspStop = "stop", LspStart = "enable" } do
  vim.api.nvim_create_user_command(name, function(info)
    vim.cmd.lsp { sub, unpack(info.fargs) }
  end, { nargs = "*", complete = client_names, desc = ":lsp " .. sub })
end
vim.api.nvim_create_user_command("LspInfo", "checkhealth vim.lsp", { desc = "LSP status" })
vim.api.nvim_create_user_command("LspLog", function() vim.cmd.tabnew(vim.lsp.log.get_filename()) end, {})

-- When a client goes away (e.g. on restart), Nvim 0.12 can leave its diagnostics
-- on screen. Clear every diagnostic namespace that belonged to that client.
vim.api.nvim_create_autocmd("LspDetach", {
  group = vim.api.nvim_create_augroup("clear_stale_lsp_diagnostics", { clear = true }),
  callback = function(args)
    local prefix = ("nvim.lsp.%s.%d."):format(
      (vim.lsp.get_client_by_id(args.data.client_id) or { name = "" }).name,
      args.data.client_id
    )
    vim.schedule(function()
      for id, ns in pairs(vim.diagnostic.get_namespaces()) do
        if vim.startswith(ns.name, prefix) then vim.diagnostic.reset(id, args.buf) end
      end
    end)
  end,
})
