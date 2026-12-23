--- lazy.nvim installation
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable", -- latest stable release
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

local function copy_node_path(state, use_relative_path)
    local node = state.tree:get_node()
    if not node then
        vim.notify("No Neo-tree node selected", vim.log.levels.WARN)
        return
    end

    local path = vim.fn.fnamemodify(node:get_id(), use_relative_path and ":." or ":p")
    vim.fn.setreg("+", path)
    vim.notify("Copied path: " .. path)
end

-- Intentionally consume horizontal-scroll commands without affecting tree navigation.
local function block_horizontal_scroll() end

require("lazy").setup({
    -- Auto-completion engine
    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "onsails/lspkind.nvim",
            "neovim/nvim-lspconfig",
            "hrsh7th/cmp-nvim-lsp", -- lsp auto-completion
            "hrsh7th/cmp-buffer", -- buffer auto-completion
            "hrsh7th/cmp-path", -- path auto-completion
            "hrsh7th/cmp-cmdline", -- cli auto-completion
        },
        config = function()
            require("config.nvim-cmp")
        end,
    },
    -- Code snippet engine
    {
        "L3MON4D3/LuaSnip",
        version = "v2.*",
        event = "InsertEnter",
    },
    -- LSP manager
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "mason-org/mason.nvim",
            "mason-org/mason-lspconfig.nvim",
        },
        init = function()
            require("lsp")
        end,
        config = function()
            -- 1. Setup Mason
            require("mason").setup({
                ui = { icons = { package_installed = "✓" } },
            })

            -- 2. Setup Mason-lspconfig to bridge with lspconfig
            require("mason-lspconfig").setup({
                ensure_installed = {
                    -- Web Development
                    "html", -- HTML
                    "cssls", -- CSS
                    "ts_ls", -- TypeScript/JavaScript
                    "eslint", -- JS/TS linting
                    "tailwindcss", -- Tailwind CSS

                    -- Backend/Systems
                    "rust_analyzer", -- Rust
                    "gopls", -- Go
                    "pyright", -- Python
                    "omnisharp", -- C# (Unity, .NET)

                    -- Config/Data formats
                    "jsonls", -- JSON
                    "yamlls", -- YAML
                    "taplo", -- TOML
                    "lua_ls", -- Lua (Neovim config)

                    -- DevOps/Infrastructure
                    "bashls", -- Bash/Shell scripts
                    "dockerls", -- Dockerfile
                    "docker_compose_language_service", -- Docker Compose

                    -- Markup/Documentation
                    "marksman", -- Markdown
                },
            })

            -- Ensure binaries for conform.nvim are also available
            local registry = require("mason-registry")
            local formatters = {
                "prettier", -- JS/TS/HTML/CSS/JSON/YAML/Markdown
                "stylua", -- Lua
                "black", -- Python
                "isort", -- Python imports
                "csharpier", -- C#
                "gofumpt", -- Go (stricter gofmt)
                "shfmt", -- Shell scripts
            }
            for _, formatter in ipairs(formatters) do
                local ok, p = pcall(registry.get_package, formatter)
                if ok and not p:is_installed() then
                    -- Install async so it doesn't block startup/shutdown
                    vim.schedule(function()
                        pcall(function()
                            p:install()
                        end)
                    end)
                end
            end

            -- 2. New 0.11+ / v3.0 syntax: Use vim.lsp.config
            -- We define the configuration for jsonls
            vim.lsp.config("jsonls", {
                -- We explicitly exclude "jsonl" from being handled by the LSP
                -- This keeps highlighting (via filetype) but prevents LSP errors
                filetypes = { "json", "jsonc" },
                settings = {
                    json = {
                        validate = { enable = true },
                    },
                },
            })

            vim.lsp.config("eslint", {
                filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
                settings = {
                    format = { enable = true },
                    rules = {
                        indent = { "error", 4 },
                    },
                },
            })

            vim.lsp.config("ts_ls", {
                filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
            })

            vim.lsp.config("html", {
                filetypes = { "html", "htmldjango" },
            })

            vim.lsp.config("cssls", {
                filetypes = { "css", "scss", "less" },
            })

            vim.lsp.config("tailwindcss", {
                filetypes = { "html", "css", "javascript", "javascriptreact", "typescript", "typescriptreact" },
            })

            vim.lsp.config("rust_analyzer", {
                filetypes = { "rust" },
                root_dir = vim.fs.root(0, { "Cargo.toml" }),
                settings = {
                    ["rust-analyzer"] = {
                        cargo = { allFeatures = true },
                        checkOnSave = { command = "clippy" },
                    },
                },
            })

            vim.lsp.config("gopls", {
                filetypes = { "go", "gomod", "gowork", "gotmpl" },
                root_dir = vim.fs.root(0, { "go.work", "go.mod", ".git" }),
            })

            vim.lsp.config("pyright", {
                filetypes = { "python" },
                settings = {
                    python = {
                        analysis = {
                            autoSearchPaths = true,
                            useLibraryCodeForTypes = true,
                        },
                    },
                },
                on_init = function(client)
                    -- Point Pyright at the activated venv's interpreter so it
                    -- can resolve imports from that venv's site-packages
                    local venv = vim.env.VIRTUAL_ENV
                    if venv then
                        local python = venv .. "/bin/python"
                        if vim.fn.filereadable(python) == 1 then
                            client.config.settings.python.defaultInterpreterPath = python
                            client.config.initOptions = {
                                settings = {
                                    python = {
                                        defaultInterpreterPath = python,
                                    },
                                },
                            }
                        end
                    end
                end,
            })

            vim.lsp.config("omnisharp", {
                filetypes = { "cs" },
                root_dir = vim.fs.root(0, { ".git", ".sln", ".csproj" }),
            })

            vim.lsp.config("yamlls", {
                settings = {
                    redhat = { telemetry = { enabled = false } },
                    yaml = {
                        format = {
                            enable = true,
                            proseWrap = "preserve",
                            printWidth = 80,
                        },
                        validate = true,
                    },
                },
            })

            vim.lsp.config("taplo", {
                filetypes = { "toml" },
            })

            vim.lsp.config("bashls", {
                filetypes = { "sh", "bash", "zsh" },
            })

            vim.lsp.config("dockerls", {
                filetypes = { "dockerfile" },
            })

            vim.lsp.config("docker_compose_language_service", {
                filetypes = { "yaml.docker-compose" },
            })

            vim.lsp.config("marksman", {
                filetypes = { "markdown" },
            })

            vim.lsp.config("lua_ls", {
                filetypes = { "lua" },
            })

            -- 3. To actually "start" the server automatically based on the config above
            -- Web Development
            vim.lsp.enable("html")
            vim.lsp.enable("cssls")
            vim.lsp.enable("ts_ls")
            vim.lsp.enable("eslint")
            vim.lsp.enable("tailwindcss")

            -- Backend/Systems
            vim.lsp.enable("rust_analyzer")
            vim.lsp.enable("gopls")
            vim.lsp.enable("pyright")
            vim.lsp.enable("omnisharp")

            -- Config/Data formats
            vim.lsp.enable("jsonls")
            vim.lsp.enable("yamlls")
            vim.lsp.enable("taplo")
            vim.lsp.enable("lua_ls")

            -- DevOps/Infrastructure
            vim.lsp.enable("bashls")
            vim.lsp.enable("dockerls")
            vim.lsp.enable("docker_compose_language_service")

            -- Markup/Documentation
            vim.lsp.enable("marksman")
        end,
    },

    "Hoffs/omnisharp-extended-lsp.nvim",
    -- "pangloss/vim-javascript",
    -- "maxmellon/vim-jsx-pretty",
    {
        "numToStr/Comment.nvim",
        dependencies = {
            "JoosepAlviste/nvim-ts-context-commentstring",
        },
        opts = function()
            return {
                pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
            }
        end,
        event = { "BufReadPost", "BufNewFile" },
    },
    -- Colorscheme
    "tanvirtin/monokai.nvim",
    "Mofiqul/vscode.nvim",
    "tomasiser/vim-code-dark",
    "olimorris/onedarkpro.nvim",
    { import = "config.neoscroll" },
    -- merge tool
    "sindrets/diffview.nvim",
    -- Git signs in gutter with hunk navigation
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            signs = {
                add = { text = "│" },
                change = { text = "│" },
                delete = { text = "_" },
                topdelete = { text = "‾" },
                changedelete = { text = "~" },
                untracked = { text = "┆" },
            },
            signcolumn = true, -- Toggle with `:Gitsigns toggle_signs`
            numhl = false, -- Toggle with `:Gitsigns toggle_numhl`
            linehl = false, -- Toggle with `:Gitsigns toggle_linehl`
            word_diff = false, -- Toggle with `:Gitsigns toggle_word_diff`
            watch_gitdir = {
                follow_files = true,
            },
            auto_attach = true,
            attach_to_untracked = true,
            current_line_blame = false, -- Toggle with `:Gitsigns toggle_current_line_blame`
            current_line_blame_opts = {
                virt_text = true,
                virt_text_pos = "eol", -- 'eol' | 'overlay' | 'right_align'
                delay = 1000,
                ignore_whitespace = false,
                virt_text_priority = 100,
            },
            on_attach = function(bufnr)
                local gitsigns = require("gitsigns")

                local function map(mode, l, r, opts)
                    opts = opts or {}
                    opts.buffer = bufnr
                    vim.keymap.set(mode, l, r, opts)
                end

                -- Navigation (like ]e for errors, but ]c for git changes)
                map("n", "]c", function()
                    if vim.wo.diff then
                        vim.cmd.normal({ "]c", bang = true })
                    else
                        gitsigns.nav_hunk("next")
                    end
                end, { desc = "Next git hunk" })

                map("n", "[c", function()
                    if vim.wo.diff then
                        vim.cmd.normal({ "[c", bang = true })
                    else
                        gitsigns.nav_hunk("prev")
                    end
                end, { desc = "Previous git hunk" })

                -- Actions
                map("n", "<leader>hs", gitsigns.stage_hunk, { desc = "Stage hunk" })
                map("n", "<leader>hr", gitsigns.reset_hunk, { desc = "Reset hunk" })
                map("v", "<leader>hs", function()
                    gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
                end, { desc = "Stage hunk (visual)" })
                map("v", "<leader>hr", function()
                    gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
                end, { desc = "Reset hunk (visual)" })
                map("n", "<leader>hS", gitsigns.stage_buffer, { desc = "Stage buffer" })
                map("n", "<leader>hu", gitsigns.undo_stage_hunk, { desc = "Undo stage hunk" })
                map("n", "<leader>hR", gitsigns.reset_buffer, { desc = "Reset buffer" })
                map("n", "<leader>hp", gitsigns.preview_hunk, { desc = "Preview hunk" })
                map("n", "<leader>hb", function()
                    gitsigns.blame_line({ full = true })
                end, { desc = "Blame line" })
                map("n", "<leader>tb", gitsigns.toggle_current_line_blame, { desc = "Toggle blame" })
                map("n", "<leader>hd", gitsigns.diffthis, { desc = "Diff this" })
                map("n", "<leader>hD", function()
                    gitsigns.diffthis("~")
                end, { desc = "Diff this ~" })
                map("n", "<leader>td", gitsigns.toggle_deleted, { desc = "Toggle deleted" })

                -- Text object
                map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", { desc = "Select hunk" })
            end,
        },
    },
    -- gutentags (like intellisense)
    {
        "ludovicchabant/vim-gutentags",
        cond = function()
            return vim.fn.executable("ctags") == 1
        end,
        config = function()
            vim.g.gutentags_ctags_tagfile = ".tags"
            vim.g.gutentags_enabled = 1
            vim.g.gutentags_generate_on_new = 1
            local ctags_config = vim.fn.expand("~/.config/ctags")
            if vim.fn.filereadable(ctags_config) == 1 then
                vim.g.gutentags_ctags_extra_args = { "--options=" .. ctags_config }
            end
            vim.g.gutentags_exclude_filetypes = {}
            vim.g.gutentags_ctags_exclude_project_roots = {
                "~/.config",
                "/usr/local",
                "/opt/homebrew",
                "/home/linuxbrew/.linuxbrew",
            }
            -- vim.g.gutentags_ctags_tagfile = ".tags"
            vim.g.gutentags_project_root = { ".git", ".hg", ".svn", ".bzr", ".root" }
            -- vim.g.gutentags_trace = 1
        end,
    },
    -- Avante.nvim - AI-powered code assistance with local Ollama support
    {
        "yetone/avante.nvim",
        event = "VeryLazy",
        lazy = false,
        version = false,
        opts = {
            provider = "ollama",
            auto_suggestions_provider = "ollama_suggestions",
            log_level = "info",
            behaviour = {
                auto_suggestions = false, -- Disabled: manual trigger via <M-/> or :AvanteSuggest to prevent process/file exhaustion
            },
            providers = {
                -- Main Ollama provider for Chat, Ask, Edit
                ollama = {
                    ["local"] = true,
                    endpoint = "http://127.0.0.1:11434",
                    model = "qwen3.6:latest",
                    api_key_name = "", -- No API key needed for local Ollama
                    is_env_set = function()
                        local ok, ollama = pcall(require, "avante.providers.ollama")
                        if ok and ollama.check_endpoint_alive then
                            return ollama.check_endpoint_alive()
                        end
                        return true
                    end,
                    extra_request_body = {
                        keep_alive = "24h", -- Keep the model in memory for 24 hours
                    },
                },
                -- Lighter, ultra-fast provider for inline auto-suggestions (using Instruct/Chat model)
                ollama_suggestions = {
                    __inherited_from = "ollama",
                    endpoint = "http://127.0.0.1:11434",
                    model = "qwen3.6:latest",
                    api_key_name = "", -- No API key needed for local Ollama
                    is_env_set = function()
                        local ok, ollama = pcall(require, "avante.providers.ollama")
                        if ok and ollama.check_endpoint_alive then
                            return ollama.check_endpoint_alive()
                        end
                        return true
                    end,
                    extra_request_body = {
                        keep_alive = "24h", -- Keep the model in memory for 24 hours
                    },
                },
            },
            mappings = {
                suggestion = {
                    accept = "<C-Down>", -- Accept suggestion with Ctrl+Down (Old Codeium style)
                    next = "<C-Up>", -- Cycle to next suggestion
                    prev = "<C-S-Up>", -- Cycle to previous suggestion
                    dismiss = "<C-Left>", -- Dismiss suggestion
                },
            },
            suggestion = {
                debounce = 1000, -- Safe debounce to avoid piling up async curl jobs
                throttle = 1000, -- Safe throttle
            },
        },
        build = "make",
        rocks = { "mega.cmdparse", "mega.logging" },
        config = function(_, opts)
            require("avante").setup(opts)

            -- Function to manually trigger an Avante suggestion at cursor
            local function trigger_suggestion()
                local avante = require("avante")
                local _, _, suggestion = avante.get()
                if not suggestion then
                    avante._init(vim.api.nvim_get_current_tabpage())
                    _, _, suggestion = avante.get()
                end
                if suggestion then
                    suggestion:suggest()
                end
            end

            -- User command to manually trigger inline suggestion
            vim.api.nvim_create_user_command("AvanteSuggest", trigger_suggestion, {
                desc = "Manually trigger Avante inline suggestion",
            })

            -- User command to toggle background auto-suggestions on/off
            vim.api.nvim_create_user_command("AvanteToggleSuggestion", function()
                require("avante").toggle.suggestion()
            end, {
                desc = "Toggle Avante background auto-suggestions",
            })

            -- Shortcuts to manually trigger completions
            -- Insert mode: <M-/> (Option + /) and <M-\> (Option + \)
            vim.keymap.set("i", "<M-/>", trigger_suggestion, { desc = "Avante: manually trigger suggestion" })
            vim.keymap.set("i", "<M-\\>", trigger_suggestion, { desc = "Avante: manually trigger suggestion" })
            -- Normal mode: <leader>ag (Avante Generate)
            vim.keymap.set("n", "<leader>ag", trigger_suggestion, { desc = "Avante: manually trigger suggestion" })

            -- User command to switch suggestion provider
            vim.api.nvim_create_user_command("AvanteSwitchSuggestionProvider", function()
                local cfg = require("avante.config")
                local current = cfg.auto_suggestions_provider
                local next_provider = (current == "copilot") and "ollama_suggestions" or "copilot"
                cfg.auto_suggestions_provider = next_provider
                vim.notify(
                    "Avante auto suggestions provider switched to: " .. next_provider,
                    vim.log.levels.INFO,
                    { title = "Avante" }
                )
            end, {})

            -- Keymap to toggle/switch suggestions provider
            vim.keymap.set(
                "n",
                "<leader>as",
                "<cmd>AvanteSwitchSuggestionProvider<CR>",
                { desc = "Toggle Avante suggestion provider" }
            )
        end,
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "stevearc/dressing.nvim",
            "nvim-lua/plenary.nvim",
            "MunifTanjim/nui.nvim",
            -- Required by avante's plugin/avante.lua command setup (require("mega.cmdparse")).
            -- Without these, startup fails with: module 'mega.cmdparse' not found
            { "ColinKennedy/mega.cmdparse", dependencies = { "ColinKennedy/mega.logging" } },
            "nvim-tree/nvim-web-devicons",
            {
                "zbirenbaum/copilot.lua",
                cmd = "Copilot",
                event = "InsertEnter",
                config = function()
                    require("copilot").setup({
                        suggestion = { enabled = false }, -- Avante manages suggestions itself
                        panel = { enabled = false },
                    })
                end,
            },
            {
                "HakonHarnes/img-clip.nvim",
                event = "VeryLazy",
                opts = {
                    default = {
                        embed_image_as_base64 = false,
                        prompt_for_file_name = false,
                        drag_and_drop = {
                            insert_mode = true,
                        },
                    },
                },
            },
            {
                "MeanderingProgrammer/render-markdown.nvim",
                opts = {
                    file_types = { "markdown", "Avante" },
                },
                ft = { "markdown", "Avante" },
            },
        },
    },
    -- Tree-sitter for syntax highlighting
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        build = ":TSUpdate",
        lazy = false, -- The new main branch API requires lazy = false
        event = { "BufReadPost", "BufNewFile" },
        dependencies = {
            "JoosepAlviste/nvim-ts-context-commentstring",
            "nvim-treesitter/nvim-treesitter-context",
        },
        config = function()
            -- Configure context commentstring for TSX/JSX
            require("ts_context_commentstring").setup({
                enable_autocmd = false,
            })

            -- New nvim-treesitter v3.0+ API for parser installation
            -- Using parser_install.ensure_installed is the correct way to ensure parsers are present
            require("nvim-treesitter").setup({
                parser_install = {
                    ensure_installed = {
                        "lua",
                        "vim",
                        "vimdoc",
                        "html",
                        "css",
                        "scss",
                        "javascript",
                        "typescript",
                        "tsx",
                        "python",
                        "rust",
                        "go",
                        "c_sharp",
                        "json",
                        "yaml",
                        "toml",
                        "bash",
                        "dockerfile",
                        "markdown",
                        "markdown_inline",
                    },
                },
                highlight = {
                    enable = true,
                },
                indent = {
                    enable = true,
                    disable = { "yaml" }, -- Fall back to Vim runtime GetYAMLIndent() for reliable list/mapping indent
                },
            })

            -- Enable treesitter highlighting for specific filetypes
            vim.api.nvim_create_autocmd("FileType", {
                pattern = {
                    "lua",
                    "vim",
                    "vimdoc",
                    "html",
                    "css",
                    "scss",
                    "javascript",
                    "javascriptreact",
                    "typescript",
                    "typescriptreact",
                    "python",
                    "rust",
                    "go",
                    "cs",
                    "json",
                    "jsonc",
                    "yaml",
                    "toml",
                    "sh",
                    "bash",
                    "zsh",
                    "dockerfile",
                    "markdown",
                },
                callback = function()
                    pcall(vim.treesitter.start)
                end,
            })

            -- Disable treesitter for latex
            vim.api.nvim_create_autocmd("FileType", {
                pattern = { "latex", "tex" },
                callback = function()
                    vim.treesitter.stop()
                end,
            })
        end,
    },
    -- Treesitter Context - shows function/class context at top while scrolling
    {
        "nvim-treesitter/nvim-treesitter-context",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            enable = true,
            max_lines = 3, -- Maximum number of context lines to show
            min_window_height = 0, -- Minimum editor window height to enable context
            line_numbers = true, -- Show line numbers in context
            multiline_threshold = 1, -- Maximum number of lines to show for a single context
            trim_scope = "outer", -- Which context lines to discard if max_lines is exceeded
            mode = "cursor", -- Line used to calculate context. 'cursor' or 'topline'
            separator = "─", -- Separator line under context (use nil to disable)
            zindex = 20, -- Z-index of the context window
        },
        config = function(_, opts)
            require("treesitter-context").setup(opts)

            -- Set custom highlight for context background and separator
            vim.api.nvim_set_hl(0, "TreesitterContext", { bg = "#2d3149" }) -- Subtle background
            vim.api.nvim_set_hl(0, "TreesitterContextLineNumber", { bg = "#2d3149", fg = "#7aa2f7" })
            vim.api.nvim_set_hl(0, "TreesitterContextSeparator", { fg = "#565f89" }) -- Separator line color
        end,
    },
    {
        "3rd/image.nvim",
        ft = { "markdown", "quarto" },
        -- Only enable if we have imagemagick and terminal supports images
        cond = function()
            -- Check if imagemagick is installed
            if vim.fn.executable("magick") == 0 and vim.fn.executable("convert") == 0 then
                return false
            end
            -- Check terminal support
            local term = vim.env.TERM_PROGRAM or vim.env.TERM or ""
            return term:match("iTerm")
                or term:match("kitty")
                or term:match("WezTerm")
                or vim.fn.executable("ueberzugpp") == 1
        end,
        build = false, -- Don't auto-build, let it manage itself
        opts = {
            backend = "kitty", -- iTerm2 supports kitty protocol
            integrations = {
                markdown = {
                    enabled = true,
                    clear_in_insert_mode = false,
                    download_remote_images = true,
                    only_render_image_at_cursor = false,
                },
            },
            max_width = 100,
            max_height = 12,
            max_height_window_percentage = 50,
            window_overlap_clear_enabled = false,
            window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "" },
        },
    },
    {
        "MeanderingProgrammer/render-markdown.nvim",
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "nvim-tree/nvim-web-devicons",
            "echasnovski/mini.icons",
            "3rd/image.nvim",
        },
        ft = { "markdown", "quarto" },
        config = function()
            require("render-markdown").setup({
                enabled = true,
                file_types = { "markdown", "quarto" },
                render_modes = true,
                latex = { enabled = false },
                html = { enabled = false },
                -- Anti-conceal: show raw text on cursor line for easier editing
                -- disabled_modes = { 'n' } disables anti-conceal in normal mode
                -- This means in normal mode, rendered view stays even on cursor line
                -- In other modes (insert, visual), raw text shows on cursor line
                anti_conceal = {
                    enabled = true,
                    disabled_modes = { "n" }, -- Disable anti-conceal in normal mode
                    above = 0, -- Number of lines above cursor to show raw
                    below = 0, -- Number of lines below cursor to show raw
                    ignore = {
                        code_background = true,
                        indent = true,
                        sign = true,
                        virtual_lines = true,
                    },
                },
                -- Use the beautiful Unicode icons since your terminal supports them
                heading = {
                    enabled = true,
                    icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
                },
                bullet = {
                    enabled = true,
                    icons = { "●", "○", "◆", "◇" },
                },
                checkbox = {
                    enabled = true,
                    checked = {
                        icon = " ",
                        highlight = "RenderMarkdownChecked",
                    },
                    unchecked = {
                        icon = "󰄱 ",
                        highlight = "RenderMarkdownUnchecked",
                    },
                    custom = {
                        -- inprogress = { raw = "[/]", hightlight="DiagnosticWarn" },
                        in_progress = { raw = "[/]", rendered = "󱎖 ", highlight = "Comment" },
                        zero = { raw = "[0]", rendered = "󰎡 ", highlight = "RenderMarkdownCheckboxZero" },
                        one = { raw = "[1]", rendered = "󰎤 ", highlight = "RenderMarkdownCheckboxOne" },
                        two = { raw = "[2]", rendered = "󰎧 ", highlight = "RenderMarkdownCheckboxTwo" },
                        three = { raw = "[3]", rendered = "󰎪 ", highlight = "RenderMarkdownCheckboxThree" },
                        four = { raw = "[4]", rendered = "󰎭 ", highlight = "RenderMarkdownCheckboxFour" },
                        five = { raw = "[5]", rendered = "󰎱 ", highlight = "RenderMarkdownCheckboxFive" },
                        six = { raw = "[6]", rendered = "󰎳 ", highlight = "RenderMarkdownCheckboxSix" },
                        seven = { raw = "[7]", rendered = "󰎶 ", highlight = "RenderMarkdownCheckboxSeven" },
                        eight = { raw = "[8]", rendered = "󰎹 ", highlight = "RenderMarkdownCheckboxEight" },
                        nine = { raw = "[9]", rendered = "󰎼 ", highlight = "RenderMarkdownCheckboxNine" },
                        cancelled = {
                            raw = "[-]",
                            rendered = " ",
                            highlight = "Comment",
                            scope_highlight = "Strikethrough",
                        },
                        urgent = { raw = "[!]", rendered = " ", highlight = "ErrorMsg" }, -- Exclamation icon
                        question = { raw = "[?]", rendered = " ", highlight = "Question" }, -- Questionmark icon
                    },
                },
                -- Mermaid diagram support
                code = {
                    enabled = true,
                    sign = true,
                    style = "full",
                    position = "left",
                    width = "block",
                    left_pad = 0,
                    right_pad = 0,
                    min_width = 0,
                    language_pad = 0,
                    border = "thin",
                    above = "▄",
                    below = "▀",
                    highlight = "RenderMarkdownCode",
                    highlight_inline = "RenderMarkdownCodeInline",
                },
                pipe_table = {
                    enabled = true,
                    preset = "round",
                    style = "full",
                    -- Wrap table cells to fit window width (requires vim.wo.wrap)
                    -- Disabled: wrapped tables use marks:replace which is unconditionally
                    -- hidden when cursor is on the row (ignores anti_conceal settings).
                    -- See: https://github.com/MeanderingProgrammer/render-markdown.nvim/issues/692
                    wrap = false,
                    -- Minimum column width for readability
                    min_width = 3,
                    -- Padding between cell content and borders
                    padding = 1,
                },
                -- Enable debugging to see what's happening
                log_level = "info",
            })
        end,
    },
    {
        "jghauser/follow-md-links.nvim",
    },
    {
        "tlsharkey/mdkite.nvim",
        branch = "overlay-live-update",
        dependencies = { "selimacerbas/kitehost.nvim" },
        cmd = { "MdKite" },
        ft = { "markdown" },
        config = function()
            require("mdkite").setup({
                instance_mode = "takeover", -- one shared tab, like mkdp did
                port = 0, -- 0 = auto (8421 for takeover)
                open_browser = true, -- system default browser
                default_theme = "dark", -- was vim.g.mkdp_theme
                debounce_ms = 300,
            })

            -- Keymaps
            vim.keymap.set("n", "<leader>mp", "<cmd>MdKite toggle<cr>", { desc = "Markdown Preview (browser)" })
            vim.keymap.set("n", "<leader>ms", "<cmd>MdKite stop<cr>", { desc = "Stop Markdown Preview" })
        end,
    },
    -- LaTeX support. Loaded at startup rather than on a filetype trigger: this
    -- is a legacy Vim plugin, and its after/ftplugin hooks need to be on the
    -- runtimepath before the first FileType event fires.
    {
        "lervag/vimtex",
        lazy = false,
        cond = function()
            return require("latex").has_tex()
        end,
        init = function()
            local latex = require("latex")

            -- Unset means "use VimTeX's own per-OS default viewer".
            local method, general_viewer = latex.detect_viewer()
            if method then
                vim.g.vimtex_view_method = method
                if general_viewer then
                    vim.g.vimtex_view_general_viewer = general_viewer
                end
            end

            -- Keep build artefacts out of the project root.
            vim.g.vimtex_compiler_latexmk = {
                out_dir = ".latex",
            }
        end,
    },
    -- Kubernetes / Helm templates syntax support
    {
        "towolf/vim-helm",
        ft = { "helm" },
    },
    -- GUI Stuff
    {
        "echasnovski/mini.icons",
        opts = {},
        lazy = true,
        specs = {
            { "nvim-tree/nvim-web-devicons", enabled = false, optional = true },
        },
        init = function()
            package.preload["nvim-web-devicons"] = function()
                require("mini.icons").mock_nvim_web_devicons()
                return package.loaded["nvim-web-devicons"]
            end
        end,
    },
    {
        "nvim-neo-tree/neo-tree.nvim",
        branch = "v3.x",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-tree/nvim-web-devicons", -- not strictly required, but recommended
            "MunifTanjim/nui.nvim",
            -- {"3rd/image.nvim", opts = {}}, -- Optional image support in preview window: See `# Preview Mode` for more information
        },
        lazy = false, -- neo-tree will lazily load itself
        keys = {
            { "fe", "<cmd>Neotree<CR>", desc = "Neo-tree" },
        },
        ---@module "neo-tree"
        ---@type neotree.Config?
        opts = {
            -- fill any relevant options here
            window = {
                width = 30,
                mappings = {
                    ["zh"] = block_horizontal_scroll,
                    ["zl"] = block_horizontal_scroll,
                    ["zH"] = block_horizontal_scroll,
                    ["zL"] = block_horizontal_scroll,
                    ["zs"] = block_horizontal_scroll,
                    ["ze"] = block_horizontal_scroll,
                    ["<ScrollWheelLeft>"] = block_horizontal_scroll,
                    ["<ScrollWheelRight>"] = block_horizontal_scroll,
                    ["<S-ScrollWheelLeft>"] = block_horizontal_scroll,
                    ["<S-ScrollWheelRight>"] = block_horizontal_scroll,
                    ["P"] = {
                        "toggle_preview",
                        config = {
                            use_float = true,
                        },
                    },
                },
            },
            filesystem = {
                window = {
                    mappings = {
                        ["<leader>yp"] = function(state)
                            copy_node_path(state, false)
                        end,
                        ["<leader>yr"] = function(state)
                            copy_node_path(state, true)
                        end,
                        ["<leader>YR"] = function(state)
                            copy_node_path(state, true)
                        end,
                        ["Y"] = function(state)
                            copy_node_path(state, true)
                        end,
                    },
                },
                filtered_items = {
                    visible = true,
                    hide_dotfiles = false,
                    hide_gitignored = false,
                },
            },
        },
    },
    {
        "nvim-telescope/telescope.nvim",
        tag = "0.1.8",
        dependencies = { "nvim-lua/plenary.nvim" },
        keys = {
            { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find Files" },
            { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live Grep" },
            { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
            { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help Tags" },
        },
        config = function()
            local previewers_utils = require("telescope.previewers.utils")

            -- Override the default highlighter to not use treesitter
            -- This fixes compatibility with treesitter v3.0+ API changes
            previewers_utils.highlighter = function(bufnr, ft)
                -- Use vim's regex-based syntax highlighting instead of treesitter
                vim.bo[bufnr].syntax = "on"
                if ft and ft ~= "" then
                    pcall(vim.cmd, "setlocal filetype=" .. ft)
                end
            end

            require("telescope").setup({
                defaults = {
                    file_ignore_patterns = {
                        "node_modules",
                        "build",
                        "dist",
                        "%.d%.ts$",
                        "%.git/",
                        "__pycache__/",
                        "target/",
                        "vendor/",
                        "%.jar",
                        "%.war",
                        "%.lock",
                        "%.DS_Store",
                    },
                },
            })
        end,
    },
    {
        "akinsho/bufferline.nvim",
        version = "*",
        dependencies = "nvim-tree/nvim-web-devicons",
        config = function()
            require("config.bufferline")
        end,
    },
    {
        "img-paste-devs/img-paste.vim",
        ft = { "markdown", "quarto" },
    },
    -- Python Notebooks
    {
        "goerz/jupytext.nvim",
        version = "0.2.0",
        opts = {},
    },
    {
        "benlubas/molten-nvim",
        version = "^1.0.0", -- use version <2.0.0 to avoid breaking changes
        dependencies = { "3rd/image.nvim" },
        build = ":UpdateRemotePlugins",
        cond = function()
            return vim.fn.executable("jupyter") == 1 or vim.fn.executable("ipython") == 1
        end,
        ft = { "python", "julia", "r", "quarto", "markdown" },
        init = function()
            -- Configuration for molten-nvim
            vim.g.molten_image_provider = "image.nvim"
            vim.g.molten_output_win_max_height = 20
            vim.g.molten_auto_open_output = false
            vim.g.molten_wrap_output = true
            vim.g.molten_virt_text_output = true
            vim.g.molten_virt_lines_off_by_1 = true
        end,
        config = function()
            -- FileType autocmd for Jupyter/Quarto cell execution keymaps
            vim.api.nvim_create_autocmd("FileType", {
                pattern = { "python", "julia", "r", "quarto", "markdown" },
                callback = function()
                    -- Activate quarto for this buffer (enables cell recognition)
                    pcall(function()
                        require("quarto").activate()
                    end)

                    -- Initialize molten for the buffer (smart venv detection)
                    vim.keymap.set("n", "<leader>mi", function()
                        require("jupyter-venv").init_molten()
                    end, { buffer = true, desc = "Initialize Molten (smart venv)", silent = true })

                    -- Check current environment
                    vim.keymap.set("n", "<leader>me", function()
                        require("jupyter-venv").check_environment()
                    end, { buffer = true, desc = "Check Python environment", silent = true })

                    -- Cell execution (with proper # %% support for Python files)
                    vim.keymap.set("n", "<leader>rc", function()
                        require("molten-cells").run_cell()
                    end, { buffer = true, desc = "Run cell", silent = true })

                    -- Wrap Molten commands in pcall for safety
                    vim.keymap.set("v", "<leader>r", function()
                        pcall(vim.cmd, "MoltenEvaluateVisual")
                    end, { buffer = true, desc = "Run selection", silent = true })

                    vim.keymap.set("n", "<leader>rr", function()
                        pcall(vim.cmd, "MoltenReevaluateCell")
                    end, { buffer = true, desc = "Re-run cell", silent = true })

                    -- Output management
                    vim.keymap.set("n", "<leader>ro", function()
                        pcall(vim.cmd, "MoltenShowOutput")
                    end, { buffer = true, desc = "Show output", silent = true })

                    vim.keymap.set("n", "<leader>rh", function()
                        pcall(vim.cmd, "MoltenHideOutput")
                    end, { buffer = true, desc = "Hide output", silent = true })

                    vim.keymap.set("n", "<leader>rd", function()
                        pcall(vim.cmd, "MoltenDelete")
                    end, { buffer = true, desc = "Delete cell", silent = true })

                    -- Cell navigation (understands # %% markers)
                    -- Using ]j/[j since ]c/[c is used by gitsigns for git hunks
                    vim.keymap.set("n", "]j", function()
                        require("molten-cells").next_cell()
                    end, { buffer = true, desc = "Next cell", silent = true })

                    vim.keymap.set("n", "[j", function()
                        require("molten-cells").prev_cell()
                    end, { buffer = true, desc = "Previous cell", silent = true })

                    -- Interrupt/restart
                    vim.keymap.set("n", "<leader>ri", function()
                        pcall(vim.cmd, "MoltenInterrupt")
                    end, { buffer = true, desc = "Interrupt kernel", silent = true })

                    vim.keymap.set("n", "<leader>rx", function()
                        pcall(vim.cmd, "MoltenRestart!")
                    end, { buffer = true, desc = "Restart kernel", silent = true })
                end,
            })
        end,
    },
    {
        "quarto-dev/quarto-nvim", -- code snippet code completion, execution
        dependencies = {
            "jmbuhr/otter.nvim",
            "nvim-treesitter/nvim-treesitter",
        },
        ft = { "quarto", "markdown", "python" },
        config = function()
            require("quarto").setup({
                lspFeatures = {
                    enabled = true,
                    chunks = "all", -- recognize all cell marker styles
                    languages = { "python", "r", "julia", "bash" },
                    diagnostics = {
                        enabled = true,
                        triggers = { "BufWritePost" },
                    },
                    completion = {
                        enabled = true,
                    },
                },
                codeRunner = {
                    enabled = true,
                    default_method = "molten",
                    -- Never run YAML/metadata blocks
                    never_run = { "yaml" },
                },
            })
        end,
    },
    {
        "stevearc/conform.nvim",
        event = { "BufWritePre" },
        cmd = { "ConformInfo" },
        config = function()
            require("config.conform")
        end,
    },
    -- UI Enhancements
    {
        "rcarriga/nvim-notify",
        config = function()
            local notify = require("notify")
            notify.setup({
                stages = "slide", -- Smooth slide animation from right edge
                timeout = 3000,
                background_colour = "#000000",
                top_down = false, -- Default to bottom-right, will override if cursor is at top
                on_open = function(win)
                    -- Get cursor position in the current window
                    local cursor_line = vim.fn.line(".")
                    local win_height = vim.fn.winheight(0)
                    local win_top = vim.fn.line("w0")

                    -- Calculate if cursor is in top 30% of visible window
                    local cursor_relative = cursor_line - win_top + 1
                    local is_cursor_at_top = (cursor_relative / win_height) < 0.3

                    -- If cursor is at top, move notification to bottom
                    -- If cursor is at bottom/middle, move notification to top
                    if is_cursor_at_top then
                        -- Position at bottom-right
                        vim.api.nvim_win_set_config(win, {
                            relative = "editor",
                            anchor = "SE",
                            row = vim.o.lines - 2,
                            col = vim.o.columns,
                        })
                    else
                        -- Position at top-right (default)
                        vim.api.nvim_win_set_config(win, {
                            relative = "editor",
                            anchor = "NE",
                            row = 1,
                            col = vim.o.columns,
                        })
                    end
                end,
            })

            -- Wrap vim.notify to log filetype messages before they're filtered by noice
            local original_notify = notify
            vim.notify = function(msg, level, opts)
                local msg_str = tostring(msg)
                local lower_msg = msg_str:lower()

                -- Log filetype-related messages to file
                if lower_msg:match("filetype") or lower_msg:match("unknown") then
                    local log_file = vim.fn.expand("~/.config/nvim/unknownfiletypes.txt")
                    local file = io.open(log_file, "a")
                    if file then
                        file:write(
                            string.format(
                                "[%s] Level: %s - %s\n",
                                os.date("%Y-%m-%d %H:%M:%S"),
                                tostring(level or "INFO"),
                                msg_str
                            )
                        )
                        file:close()
                    end
                end

                -- Still call original notify (noice will filter it for display)
                original_notify(msg, level, opts)
            end
        end,
    },
    {
        "folke/noice.nvim",
        event = "VeryLazy",
        dependencies = {
            "MunifTanjim/nui.nvim",
            "rcarriga/nvim-notify",
        },
        opts = {
            lsp = {
                override = {
                    ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
                    ["vim.lsp.util.stylize_markdown"] = true,
                    ["cmp.entry.get_documentation"] = true,
                },
            },
            presets = {
                bottom_search = true,
                command_palette = true,
                long_message_to_split = true,
                inc_rename = false,
                lsp_doc_border = true,
            },
            routes = {
                {
                    filter = {
                        event = "notify",
                        find = "filetype",
                    },
                    opts = { skip = true },
                },
                {
                    filter = {
                        event = "notify",
                        find = "unknown",
                    },
                    view = "mini",
                    opts = {
                        -- Log it but show in cmdline instead of popup
                        skip = false,
                    },
                },
            },
        },
    },
    {
        "stevearc/dressing.nvim",
        event = "VeryLazy",
        opts = {},
    },
    {
        "kylechui/nvim-surround",
        version = "*",
        event = "VeryLazy",
        config = function()
            require("nvim-surround").setup({})
        end,
    },
    {
        "petertriho/nvim-scrollbar",
        event = { "BufReadPost", "BufNewFile" },
        config = function()
            require("scrollbar").setup({
                handle = {
                    color = "#3b4261",
                },
                marks = {
                    Search = { color = "#ff9e64" },
                    Error = { color = "#db4b4b" },
                    Warn = { color = "#e0af68" },
                    Info = { color = "#0db9d7" },
                    Hint = { color = "#1abc9c" },
                    Misc = { color = "#9d7cd8" },
                },
            })
        end,
    },
    {
        "folke/trouble.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        cmd = "Trouble",
        keys = {
            { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
            { "<leader>xd", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer Diagnostics (Trouble)" },
            { "<leader>xl", "<cmd>Trouble loclist toggle<cr>", desc = "Location List (Trouble)" },
            { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix List (Trouble)" },
        },
        opts = {},
    },
    {
        "tpope/vim-sleuth",
        event = { "BufReadPre", "BufNewFile" },
        init = function()
            -- Disable heuristics for filetypes where guessing can be problematic
            vim.g.sleuth_gitcommit_heuristics = 0
            vim.g.sleuth_markdown_heuristics = 0

            -- Number of neighbor files to scan when a file is new/empty (default: 8)
            vim.g.sleuth_neighbor_limit = 8

            -- Number of lines to inspect for modelines (default: 5)
            vim.g.sleuth_modelines = 5
        end,
    },
    {
        "lukas-reineke/indent-blankline.nvim",
        main = "ibl",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            indent = {
                char = "│",
            },
            scope = {
                enabled = true,
                show_start = true,
                show_end = false,
            },
        },
    },
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        event = "VeryLazy",
        opts = {
            options = {
                theme = "auto",
                component_separators = { left = "", right = "" },
                section_separators = { left = "", right = "" },
                globalstatus = true,
            },
            sections = {
                lualine_a = { "mode" },
                lualine_b = { "branch", "diff", "diagnostics" },
                lualine_c = { { "filename", path = 1 } },
                lualine_x = { "encoding", "fileformat", "filetype" },
                lualine_y = { "progress" },
                lualine_z = { "location" },
            },
        },
    },
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            preset = "modern",
            delay = 500,
        },
        keys = {
            {
                "<leader>?",
                function()
                    require("which-key").show({ global = false })
                end,
                desc = "Buffer Local Keymaps (which-key)",
            },
        },
    },
}, {
    -- Automatically install any missing plugins (and their declared dependencies,
    -- e.g. avante's mega.cmdparse / mega.logging) on startup instead of only
    -- showing a "not installed" notification. Safe: lazy does this without
    -- blocking startup.
    install = {
        missing = true,
    },
})
