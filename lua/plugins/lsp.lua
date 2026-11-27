return {
    {
        "williamboman/mason.nvim",
        tag = "v1.10.0",
        cmd = "Mason",
        opts = {
            pip = {
                upgrade_pip = true,
            },
        },
    },

    {
        "williamboman/mason-lspconfig.nvim",
        tag = "v1.27.0",
        lazy = "true",
        event = "BufReadPost",
        config = function() end,
    },
    {
        "neovim/nvim-lspconfig",
        tag = "v0.1.7",
        lazy = "true",
        event = "BufReadPost",
        config = function() end,
    },
    {
        "hrsh7th/nvim-cmp",
        lazy = "true",
        event = "BufReadPost",
    },
    {
        "hrsh7th/cmp-nvim-lsp",
        lazy = "true",
        event = "BufReadPost",
    },
    {
        "L3MON4D3/LuaSnip",
        lazy = "true",
        event = "BufReadPost",
    },

    {
        "VonHeikemen/lsp-zero.nvim",
        branch = "v3.x",
        lazy = "true",
        event = "BufReadPost",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",

            -- LSP Support
            "neovim/nvim-lspconfig",
            -- Autocompletion
            "hrsh7th/nvim-cmp",
            "hrsh7th/cmp-nvim-lsp",
            "L3MON4D3/LuaSnip",
        },
        config = function()
            local lsp_zero = require("lsp-zero")

            lsp_zero.on_attach(function(client, bufnr)
                local function opts(desc)
                    return { buffer = bufnr, remap = false, desc = desc }
                end

                vim.keymap.set("n", "gd", function()
                    vim.lsp.buf.definition()
                end, opts("LSP: Go to definition"))
                vim.keymap.set("n", "K", function()
                    vim.lsp.buf.hover()
                end, opts("LSP: Hover documentation"))
                vim.keymap.set("n", "<leader>vws", function()
                    vim.lsp.buf.workspace_symbol()
                end, opts("LSP: Workspace symbols"))
                vim.keymap.set("n", "<leader>vd", function()
                    vim.diagnostic.open_float()
                end, opts("LSP: Line diagnostics"))
                vim.keymap.set("n", "[d", function()
                    vim.diagnostic.goto_next()
                end, opts("LSP: Next diagnostic"))
                vim.keymap.set("n", "]d", function()
                    vim.diagnostic.goto_prev()
                end, opts("LSP: Previous diagnostic"))
                vim.keymap.set("n", "<leader>vca", function()
                    vim.lsp.buf.code_action()
                end, opts("LSP: Code action"))
                vim.keymap.set("n", "<leader>vrr", function()
                    vim.lsp.buf.references()
                end, opts("LSP: References"))
                vim.keymap.set("n", "<leader>vrn", function()
                    vim.lsp.buf.rename()
                end, opts("LSP: Rename symbol"))
                vim.keymap.set("i", "<C-h>", function()
                    vim.lsp.buf.signature_help()
                end, opts("LSP: Signature help"))
                lsp_zero.buffer_autoformat()
            end)

            local cmp = require("cmp")
            local cmp_select = { behavior = cmp.SelectBehavior.Select }

            cmp.setup({
                sources = {
                    { name = "path" },
                    { name = "nvim_lsp" },
                    { name = "nvim_lua" },
                    { name = "luasnip", keyword_length = 2 },
                    { name = "buffer", keyword_length = 3 },
                },
                formatting = lsp_zero.cmp_format(),
                mapping = cmp.mapping.preset.insert({
                    ["<C-k>"] = cmp.mapping.select_prev_item(cmp_select),
                    ["<C-j>"] = cmp.mapping.select_next_item(cmp_select),
                    ["<C-h>"] = cmp.mapping.confirm({ select = true }),
                    ["<C-Space>"] = cmp.mapping.complete(),
                    ["<C-n>"] = cmp.mapping.scroll_docs(-4),
                    ["<C-p>"] = cmp.mapping.scroll_docs(4),
                }),
            })

            -- Compilers clangd may execute to extract system includes.
            -- Only applies when compile_commands.json uses a matching compiler.
            local clangd_query_drivers = {
                "/usr/bin/arm-none-eabi-*",
            }

            require("mason-lspconfig").setup({
                ensure_installed = {
                    "rust_analyzer",
                    "clangd",
                    "cssls",
                    "html",
                    "tsserver",
                    "pyright",
                    "taplo",
                    "omnisharp",
                    "zls",
                },
                handlers = {
                    lsp_zero.default_setup,
                    lua_ls = function()
                        local lua_opts = lsp_zero.nvim_lua_ls()
                        require("lspconfig").lua_ls.setup(lua_opts)
                    end,
                    clangd = function()
                        require("lspconfig").clangd.setup({
                            cmd = {
                                "clangd",
                                "--query-driver=" .. table.concat(clangd_query_drivers, ","),
                            },
                        })
                    end,
                },
            })

            require("lspconfig").pyright.setup({})
            require("lspconfig").pyright.setup({})
            require("lspconfig").omnisharp.setup({})
            require("lspconfig").rust_analyzer.setup({
                settings = {
                    ["rust-analyzer"] = {
                        checkOnSave = {
                            allFeatures = true,
                            overrideCommand = {
                                "cargo",
                                "clippy",
                                "--workspace",
                                "--message-format=json",
                                "--all-targets",
                                "--all-features",
                            },
                        },
                    },
                },
            })

            -- Show line diagnostics automatically in hover window
            vim.o.updatetime = 250
            vim.cmd([[autocmd CursorHold,CursorHoldI * lua vim.diagnostic.open_float(nil, {focus=false})]])
        end,
    },

    -- use("nvimtools/none-ls.nvim")

    {
        "mfussenegger/nvim-lint",
        event = { "BufReadPost", "BufNewFile" },
        config = function()
            local lint = require("lint")
            lint.linters_by_ft = {
                markdown = { "vale" },
                python = { "flake8" },
                c = { "cpplint" },
                cpp = { "cpplint" },
            }

            vim.api.nvim_create_autocmd({ "BufWritePost" }, {
                callback = function()
                    lint.try_lint()
                end,
            })
        end,
    },
}
