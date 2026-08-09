return {
    -- Grundlegende Abhängigkeiten
    { "nvim-lua/plenary.nvim",                 lazy = false },
    { "christoomey/vim-tmux-navigator" },
    { "bronson/vim-visual-star-search" },
    { "crusoexia/vim-monokai" },
    { "tpope/vim-sleuth" },
    { "tpope/vim-surround" },

    -- Colorscheme — eagerly mit hoher Priorität laden
    {
        "savq/melange-nvim",
        priority = 1000,
        lazy = false,
        config = function()
            vim.cmd.colorscheme("melange")
        end,
    },

    -- Statuslinie
    {
        "nvim-lualine/lualine.nvim",
        opts = {
            options = {
                icons_enabled = true,
                theme = "nightfly",
                component_separators = "|",
                section_separators = "",
            },
        },
    },

    -- Which-key
    {
        "folke/which-key.nvim",
        config = function()
            vim.o.timeout = true
            vim.o.timeoutlen = 300
            require("which-key").setup({})
        end,
    },

    -- Kommentare
    {
        "numToStr/Comment.nvim",
        config = function()
            require("Comment").setup()
        end,
    },

    -- Telescope
    { "nvim-telescope/telescope-ui-select.nvim" },
    {
        "nvim-telescope/telescope.nvim",
        tag = "0.1.4",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            require("config/telescope")
        end,
    },
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },

    -- Treesitter (master = klassische configs-API; `main` waere der Rewrite)
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "master",
        build = ":TSUpdate",
        config = function()
            require("config.nvim-treesitter")
        end,
    },

    -- Markdown direkt im Buffer gerendert (Ueberschriften, Codebloecke,
    -- Tabellen, Checkboxen). Im Insert-Mode faellt die Zeile unter dem Cursor
    -- auf Rohtext zurueck, damit man normal editieren kann.
    {
        "MeanderingProgrammer/render-markdown.nvim",
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "nvim-tree/nvim-web-devicons",
        },
        ft = { "markdown" },
        opts = {
            heading = { sign = false },
            code = { sign = false, width = "block", right_pad = 2 },
        },
    },

    -- Autopairs
    {
        "windwp/nvim-autopairs",
        config = function()
            require("nvim-autopairs").setup({})
        end,
    },

    -- Bufferline
    {
        "akinsho/bufferline.nvim",
        dependencies = "kyazdani42/nvim-web-devicons",
        event = "BufWinEnter",
        config = function()
            require("config/bufferline")
        end,
    },

    -- Dateibaum
    {
        "nvim-tree/nvim-tree.lua",
        dependencies = "nvim-tree/nvim-web-devicons",
        config = function()
            require("config/nvimtree")
        end,
    },

    -- LSP
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
            "j-hui/fidget.nvim",
            "folke/neodev.nvim",
            "hrsh7th/cmp-nvim-lsp",
            -- installiert CLI-Tools (stylua) reproduzierbar via Mason
            "WhoIsSethDaniel/mason-tool-installer.nvim",
        },
        -- Server-Setups + LspAttach-Keymaps
        config = function()
            require("mymason")
        end,
    },
    {
        "onsails/lspkind.nvim",
        config = function()
            require("lspkind")
        end,
    },

    -- Flutter
    {
        "akinsho/flutter-tools.nvim",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "stevearc/dressing.nvim",
        },
        config = function()
            require("flutter-tools").setup({})
        end,
    },

    -- Formatting. Ruft die CLI-Tools direkt auf -- kein Fake-LSP-Server wie
    -- frueher bei none-ls/null-ls.
    {
        "stevearc/conform.nvim",
        event = { "BufWritePre" },
        cmd = { "ConformInfo" },
        opts = {
            formatters_by_ft = {
                lua = { "stylua" },
            },
            -- kein format_on_save: formatiert wird bewusst per <leader>m
        },
    },

    -- Completion
    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-nvim-lsp-signature-help",
            { "L3MON4D3/LuaSnip", build = "make install_jsregexp" },
            "saadparwaiz1/cmp_luasnip",
            "tzachar/cmp-fuzzy-buffer",
            "tzachar/fuzzy.nvim",
            "petertriho/cmp-git",
        },
        config = function()
            require("config/nvim-cmp")
        end,
    },

    -- Refactoring
    {
        "ThePrimeagen/refactoring.nvim",
        lazy = false,
        dependencies = {
            "lewis6991/async.nvim",
            "nvim-treesitter/nvim-treesitter",
        },
        config = function()
            require("refactoring").setup({})
        end,
    },

    -- Java
    { "mfussenegger/nvim-jdtls" },
}
