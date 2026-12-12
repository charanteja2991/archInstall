return {
  -- "inside" text objects on h instead of i
  {
    "nvim-mini/mini.ai",
    opts = { mappings = { inside = "h", inside_next = "hn", inside_last = "hl" } },
  },

  -- completion popup: Tab / Shift+Tab to move, Enter to accept the selected item
  {
    "saghen/blink.cmp",
    opts = {
      keymap = {
        preset = "enter",
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      },
      completion = { list = { selection = { preselect = false, auto_insert = true } } },
    },
  },

  { "neovim/nvim-lspconfig", opts = { servers = { clangd = {} } } },

  { "mason-org/mason.nvim", opts = { ensure_installed = { "clangd", "clang-format", "codelldb" } } },

  { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "c", "cpp", "cmake" } } },

  -- format on save: use the project's .clang-format, otherwise 4-space indents
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = { c = { "clang_format" }, cpp = { "clang_format" } },
      formatters = {
        clang_format = {
          prepend_args = function(_, ctx)
            if vim.fs.find({ ".clang-format", "_clang-format" }, { upward = true, path = ctx.dirname })[1] then
              return {}
            end
            return { "--style={BasedOnStyle: LLVM, IndentWidth: 4}" }
          end,
        },
      },
    },
  },

  -- debugger: codelldb, with program input/output in a Kitty window
  {
    "mfussenegger/nvim-dap",
    opts = function()
      local dap = require("dap")
      dap.adapters.codelldb = {
        type = "server",
        port = "${port}",
        executable = { command = "codelldb", args = { "--port", "${port}" } },
      }
      dap.defaults.fallback.force_external_terminal = true
      dap.defaults.fallback.external_terminal = {
        command = "kitty",
        args = { "-e", "bash", "-c", '"$@"; echo; read -rp "Press Enter to close"', "bash" },
      }
    end,
  },

  -- no empty "console" panel, since output is in Kitty
  {
    "rcarriga/nvim-dap-ui",
    opts = {
      layouts = {
        { elements = { "scopes", "watches", "stacks", "breakpoints" }, size = 40, position = "left" },
        { elements = { "repl" }, size = 8, position = "bottom" },
      },
    },
  },
}
