-- Customized on_attach function
-- See `:help vim.diagnostic.*` for documentation on any of the below functions
local opts = { noremap = true, silent = true }

-- Helper to jump to definition from within floating windows
local function goto_definition_from_float()
    local word = vim.fn.expand('<cword>')

    -- Save current position for jumplist
    vim.cmd('normal! m`')

    -- Close all floating windows
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_is_valid(win) then
            local success, config = pcall(vim.api.nvim_win_get_config, win)
            if success and config.relative ~= "" then
                pcall(vim.api.nvim_win_close, win, false)
            end
        end
    end

    -- Search for the word without adding to jumplist, then jump to definition
    vim.cmd('keepjumps normal! /' .. vim.fn.escape(word, '/\\') .. '\r')
    vim.lsp.buf.definition()
end

-- Setup autocmd to add keymap when entering floating windows
vim.api.nvim_create_autocmd("WinEnter", {
    pattern = "*",
    callback = function()
        local win = vim.api.nvim_get_current_win()
        -- Check if window is valid before getting config
        if not vim.api.nvim_win_is_valid(win) then
            return
        end

        local success, config = pcall(vim.api.nvim_win_get_config, win)
        if success and config.relative ~= "" then  -- We're in a floating window
            vim.keymap.set('n', 'gd', goto_definition_from_float, { buffer = true, silent = true })
            vim.keymap.set('n', '<space>D', function()
                local word = vim.fn.expand('<cword>')

                -- Save current position for jumplist
                vim.cmd('normal! m`')

                for _, w in ipairs(vim.api.nvim_list_wins()) do
                    if vim.api.nvim_win_is_valid(w) then
                        local ok, cfg = pcall(vim.api.nvim_win_get_config, w)
                        if ok and cfg.relative ~= "" then
                            pcall(vim.api.nvim_win_close, w, false)
                        end
                    end
                end

                -- Search for the word without adding to jumplist, then jump to type definition
                vim.cmd('keepjumps normal! /' .. vim.fn.escape(word, '/\\') .. '\r')
                vim.lsp.buf.type_definition()
            end, { buffer = true, silent = true })
        end
    end,
})

-- Configure LSP hover window size dynamically based on terminal size
local orig_hover = vim.lsp.handlers["textDocument/hover"]
vim.lsp.handlers["textDocument/hover"] = function(err, result, ctx, config)
    return orig_hover(err, result, ctx, vim.tbl_extend('force', config or {}, {
        border = "rounded",
        max_width = math.floor(vim.o.columns * 0.8),  -- 80% of terminal width
        max_height = math.floor(vim.o.lines * 0.5),   -- 50% of terminal height
    }))
end

local orig_signature_help = vim.lsp.handlers["textDocument/signatureHelp"]
vim.lsp.handlers["textDocument/signatureHelp"] = function(err, result, ctx, config)
    return orig_signature_help(err, result, ctx, vim.tbl_extend('force', config or {}, {
        border = "rounded",
        max_width = math.floor(vim.o.columns * 0.8),
        max_height = math.floor(vim.o.lines * 0.3),   -- Signature help is usually shorter
    }))
end

-- Save files changed by an LSP rename, unless they already had unsaved changes
local orig_rename = vim.lsp.handlers["textDocument/rename"]
vim.lsp.handlers["textDocument/rename"] = function(err, result, ctx, config)
    if err or not result then
        return orig_rename(err, result, ctx, config)
    end

    local uris = vim.tbl_keys(result.changes or {})
    local moved = {}
    for _, change in ipairs(result.documentChanges or {}) do
        if change.textDocument then
            table.insert(uris, change.textDocument.uri)
        elseif change.kind == "rename" then
            moved[change.oldUri] = change.newUri
        end
    end

    -- Must be checked before the edit is applied, which marks every buffer as modified
    local dirty = {}
    for _, uri in ipairs(uris) do
        dirty[uri] = vim.bo[vim.uri_to_bufnr(uri)].modified
    end

    orig_rename(err, result, ctx, config)

    for uri, was_modified in pairs(dirty) do
        if not was_modified then
            local bufnr = vim.uri_to_bufnr(moved[uri] or uri)
            vim.b[bufnr].skip_format_on_save = true
            local ok, msg = pcall(vim.api.nvim_buf_call, bufnr, function()
                vim.cmd("silent update")
            end)
            vim.b[bufnr].skip_format_on_save = nil
            if not ok then
                vim.notify("Rename: could not save " .. vim.uri_to_fname(uri) .. ": " .. msg, vim.log.levels.WARN)
            end
        end
    end
end

-- Configure diagnostic float windows with same styling
vim.diagnostic.config({
    update_in_insert = true,  -- Show diagnostics while typing in insert mode
    float = {
        border = "rounded",
        max_width = math.floor(vim.o.columns * 0.8),
        max_height = math.floor(vim.o.lines * 0.4),
        source = "always",  -- Show source of diagnostic (e.g., "eslint", "typescript")
        header = "",        -- No header text
        prefix = "",        -- No prefix for each line
    },
})
vim.keymap.set('n', '<space>e', vim.diagnostic.open_float, opts)
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, opts)
vim.keymap.set('n', ']d', vim.diagnostic.goto_next, opts)
vim.keymap.set('n', '[e', function() vim.diagnostic.goto_prev({ severity = vim.diagnostic.severity.ERROR }) end, opts)
vim.keymap.set('n', ']e', function() vim.diagnostic.goto_next({ severity = vim.diagnostic.severity.ERROR }) end, opts)
vim.keymap.set('n', '<space>q', vim.diagnostic.setloclist, opts)

-- Make <C-t> in insert mode jump back (same as normal mode)
vim.keymap.set('i', '<C-t>', '<Esc><C-t>', { noremap = true, silent = true })

-- Use an on_attach function to only map the following keys
-- after the language server attaches to the current buffer
local on_attach = function(client, bufnr)
    -- Enable completion triggered by <c-x><c-o>
    vim.bo[bufnr].omnifunc = 'v:lua.vim.lsp.omnifunc'

    -- See `:help vim.lsp.*` for documentation on any of the below functions
    local bufopts = { noremap = true, silent = true, buffer = bufnr }
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, bufopts)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, bufopts)
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, bufopts)
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, bufopts)
    vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, bufopts)
    vim.keymap.set('n', '<space>wa', vim.lsp.buf.add_workspace_folder, bufopts)
    vim.keymap.set('n', '<space>wr', vim.lsp.buf.remove_workspace_folder, bufopts)
    vim.keymap.set('n', '<space>wl', function()
        print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, bufopts)
    vim.keymap.set('n', '<space>D', vim.lsp.buf.type_definition, bufopts)
    vim.keymap.set('n', '<space>rn', vim.lsp.buf.rename, bufopts)
    vim.keymap.set('n', '<space>ca', vim.lsp.buf.code_action, bufopts)
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, bufopts)
    vim.keymap.set("n", "<space>f", function()
        local ft = vim.bo[bufnr].filetype
        if ft == "helm" then
            vim.notify("Skipping format: Helm template file", vim.log.levels.INFO)
            return
        end
        if ft == "yaml" or ft:match("^yaml%.") then
            local lines = vim.api.nvim_buf_get_lines(bufnr, 0, 50, false)
            for _, line in ipairs(lines) do
                if line:match("{{") then
                    vim.notify("Skipping format: YAML file contains template expressions {{ ... }}", vim.log.levels.INFO)
                    return
                end
            end
        end
        require("conform").format({ async = true, lsp_fallback = true })
    end, bufopts)
end

-- Automatically call on_attach when LSP attaches to a buffer
vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('UserLspConfig', {}),
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        on_attach(client, args.buf)
    end,
})
