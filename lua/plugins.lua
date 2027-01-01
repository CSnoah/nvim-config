-- plugins

-- filetype detction fix for jsx
vim.filetype.add({
    extension = {
        jsx = "javascriptreact",
        js = "javascript",
    }
})

-- diaable depricated module in nvim-treesitter
vim.g.skip_ts_context_commentstring_module = true

-- setup lazy.nvim
-- allows us to grab packages from github paths
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

-- plugin paths
local kanagawaColorScheme = "rebelot/kanagawa.nvim"
local autoPairs = "windwp/nvim-autopairs"
local nvimTreeSitter = "nvim-treesitter/nvim-treesitter"
local comment = "numToStr/Comment.nvim"
local commnetFileContext = "JoosepAlviste/nvim-ts-context-commentstring"
local autoTag = "windwp/nvim-ts-autotag" 
local miniMove = "echasnovski/mini.move"

local telescope = "nvim-telescope/telescope.nvim"
local plenary = "nvim-lua/plenary.nvim"

local telescopeFileBrowser = "nvim-telescope/telescope-file-browser.nvim"
local harpoon = "ThePrimeagen/harpoon"


-- list of plugins
require("lazy").setup({
    {
        kanagawaColorScheme,
        config = function()
            -- using a command to set the color scheme
            vim.cmd.colorscheme("kanagawa-wave")
        end
    },
    {
        autoPairs,
        event = "InsertEnter",
        config = function()
            require("nvim-autopairs").setup({})
        end
    },
    { 
        --nvimTreeSitter,
        'nvim-treesitter/nvim-treesitter', 
        run= ':TSUpdate',
        config = function()
            vim.treesitter.language.register("bash", "zsh")
            require("nvim-treesitter.configs").setup({
                ensure_installed = { 
                    "python", "c", "cpp", "lua", "vim", "vimdoc", "query", "javascript", "typescript", "tsx", "html", "bash"}, 
                auto_install = true,
                highlight = { enable = true, },
                -- autotag depricated
                -- autotag = { enable = true },
                indent = { enable = true },
            })
        end
    },

    -- commentting code
    ----------------------------------------------------------------------------------------------------------
    {
        -- https://github.com/windwp/nvim-ts-autotag
        commnetFileContext,
        config = function()
            require("ts_context_commentstring").setup({
                enable_autocmd = false,
            })
        end
    },
    {
        comment,
        config = function()
            require("Comment").setup({
                pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook()
            })
        end
    },
    ----------------------------------------------------------------------------------------------------------
    
    -- autocomplete html,jsx,etc closing tags
    ----------------------------------------------------------------------------------------------------------
    {
        autoTag,
        event = "InsertEnter",
        config = function()
            require("nvim-ts-autotag").setup()
        end,
    },
    ----------------------------------------------------------------------------------------------------------

    -- telescope
    ----------------------------------------------------------------------------------------------------------
    {
      telescope,
      dependencies = {
          plenary,
          telescopeFileBrowser,
      },
      config = function()
          local builtin = require("telescope.builtin")
          local telescope = require("telescope")
          telescope.setup({

            defaults = {
              file_ignore_patterns = {
                "node_modules",
                -- ".git",
                "dist",
                "build"
              },

              mappings = {
                i = {  
                  -- insert mode (when typing in Telescope)
                  ["<C-j>"] = "move_selection_next",
                  ["<C-k>"] = "move_selection_previous",
                },
              },
            },

            pickers={
              find_files = {
                hidden = true,
              }
            },

            extensions = {
              file_browser = {
                hijack_netrw = true,
                grouped = true,
                hidden = true,
                respect_gitignore = false,
              },
            },
        
          })

          telescope.load_extension("file_browser")

          -- vim.keymap.set("n", "<leader>ff", builtin.find_files)

          vim.keymap.set("n", "<leader>ff", function()
            local fd = vim.fn.executable("fd") == 1 and "fd" or "fdfind"

            builtin.find_files({
              prompt_title = "Find Files",
              find_command = {
                fd,
                "--hidden",
                "--exclude", ".git/*",
                "--exclude", "node_modules",
                "--exclude", "dist",
                "--exclude", "build",
              },
            })
          end)

          vim.keymap.set("n", "<leader>fg", builtin.live_grep)
          -- vim.keymap.set("n", "<leader>fb", builtin.buffers)

      vim.keymap.set("n", "<leader>fb", function()
        builtin.buffers({
          attach_mappings = function(prompt_bufnr, map)
            local actions = require("telescope.actions")
            local action_state = require("telescope.actions.state")

            map("i", "<C-x>", function()
              local selection = action_state.get_selected_entry()

              if selection and selection.bufnr then
                vim.api.nvim_buf_delete(selection.bufnr, { force = true })

                -- Refresh Telescope's buffer list
                actions.close(prompt_bufnr)
                vim.schedule(function()
                  builtin.buffers()
                end)
              end
            end)

            return true
          end,
        })
      end)

          -- vim.keymap.set("n", "<leader>fd", function()
          --   builtin.find_files({
          --     prompt_title = "find folder",
          --     find_command = {
          --       "find",
          --       ".",
          --       "-type",
          --       "d",
          --       "-not",
          --       "-path",
          --       "*/node_modules/*",
          --       "-not",
          --       "-path",
          --       "*/.git/*",
          --     },
          --   })
          -- end)
      
          vim.keymap.set("n", "<leader>fd", function()
            builtin.find_files({
              prompt_title = "find folder",
              find_command = {
                "fdfind",
                "--type",
                "d",
                "--exclude",
                ".git",
                "--exclude",
                "node_modules",
                "--exclude",
                "dist",
                "--exclude",
                "build",
              },
            })
          end)

          vim.keymap.set("n", "<leader>fe", function ()
            telescope.extensions.file_browser.file_browser()
            end
          )
          
          -- for my notes setup
          -- vim.keymap.set("n", "<leader>fn", function()
          --   telescope.extensions.file_browser.file_browser({
          --     path = "~/devnotes",
          --     prompt_title = "Notes",
          --   })
          -- end)

          -- vim.keymap.set("n", "<leader>fn", function()
          --   builtin.find_files({
          --     prompt_title = "notes",
          --     cwd = vim.fn.expand("~/devnotes"),
          --     find_command = {
          --       "fdfind",
          --       "--type",
          --       "d",
          --       "--exclude",
          --       ".git",
          --       "--exclude",
          --       "node_modules",
          --       "--exclude",
          --       "dist",
          --       "--exclude",
          --       "build",
          --     },
          --   })
          -- end)
        
          -- Search all notes
          vim.keymap.set("n", "<leader>fn", function()
            require("telescope.builtin").find_files({
              cwd = vim.fn.expand("~/devnotes"),
              prompt_title = "Find Notes",
            })
          end)

          -- Browse/manage notes
          vim.keymap.set("n", "<leader>fN", function()
            require("telescope").extensions.file_browser.file_browser({
              path = vim.fn.expand("~/devnotes"),
              cwd = vim.fn.expand("~/devnotes"),
              prompt_title = "Notes Browser",
            })
          end)

          end
        },






{
    "kiyoon/telescope-insert-path.nvim",
    dependencies = { telescope },
    keys = {
        {
            "<leader>fp",
            function()
                local path_actions = require("telescope_insert_path")
                local actions = require("telescope.actions")

                require("telescope.builtin").find_files({
                    cwd = vim.fn.getcwd(),
                    prompt_title = "Insert Relative Path",

                    attach_mappings = function(_, _)
                        actions.select_default:replace(
                            path_actions.insert_reltobufpath_i_insert
                        )
                        return true
                    end,
                })
            end,
            desc = "Insert relative file path",
        },
    },
},












    -- harpoon
    ----------------------------------------------------------------------------------------------------------
    {
        harpoon,
        branch = "harpoon2",
        dependencies = {
            "nvim-lua/plenary.nvim",
        },
        config = function()
            local harpoon = require("harpoon")

            harpoon:setup()

            local list = harpoon:list()

            -- add current file
            vim.keymap.set("n", "<leader>a", function()
                harpoon:list():add()
            end, { desc = "Harpoon add file" })

            -- open harpoon menu
            vim.keymap.set("n", "<leader>h", function()
                harpoon.ui:toggle_quick_menu(harpoon:list())
            end, { desc = "Harpoon menu" })

            -- jump to files
            vim.keymap.set("n", "<leader>1", function()
                harpoon:list():select(1)
            end)

            vim.keymap.set("n", "<leader>2", function()
                harpoon:list():select(2)
            end)

            vim.keymap.set("n", "<leader>3", function()
                harpoon:list():select(3)
            end)

            vim.keymap.set("n", "<leader>4", function()
                harpoon:list():select(4)
            end)

            -- navigate next/previous
            vim.keymap.set("n", "<leader>]", function()
                harpoon:list():next()
            end)

            vim.keymap.set("n", "<leader>[", function()
                harpoon:list():prev()
            end)
        end
    },
    -- mini.move
    ----------------------------------------------------------------------------------------------------------
  {
    miniMove,
    version = "*",
    config = function()
      require("mini.move").setup()
    end,
  },

  -- indent-blankline - for indentation dots
  -- {
  --   "lukas-reineke/indent-blankline.nvim",
  --   main = "ibl",
  --   opts = {
  --     indent = {
  --       -- char = "┊",
  --       -- char = ".",
  --       char = "\u{2E31}",
  --     },
  --     scope = {
  --       enabled = true,
  --     },
  --   },
  -- }c

  -- indent-blankline - for indentation dots
  -- {
  --   "lukas-reineke/indent-blankline.nvim",
  --   main = "ibl",
  --   opts = {
  --     indent = {
  --       char = "\u{2E31}",
  --     },
  --     scope = {
  --       enabled = true,
  --       highlight = {
  --         "RainbowRed",
  --         "RainbowYellow",
  --         "RainbowBlue",
  --         "RainbowOrange",
  --         "RainbowGreen",
  --         "RainbowViolet",
  --         "RainbowCyan",
  --       },
  --     },
  --   },
  --   config = function(_, opts)
  --     local hooks = require("ibl.hooks")
  --
  --     hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
  --       vim.api.nvim_set_hl(0, "RainbowRed", { fg = "#E06C75" })
  --       vim.api.nvim_set_hl(0, "RainbowYellow", { fg = "#E5C07B" })
  --       vim.api.nvim_set_hl(0, "RainbowBlue", { fg = "#61AFEF" })
  --       vim.api.nvim_set_hl(0, "RainbowOrange", { fg = "#D19A66" })
  --       vim.api.nvim_set_hl(0, "RainbowGreen", { fg = "#98C379" })
  --       vim.api.nvim_set_hl(0, "RainbowViolet", { fg = "#C678DD" })
  --       vim.api.nvim_set_hl(0, "RainbowCyan", { fg = "#56B6C2" })
  --     end)
  --
  --     hooks.register(
  --       hooks.type.SCOPE_HIGHLIGHT,
  --       hooks.builtin.scope_highlight_from_extmark
  --     )
  --
  --     require("ibl").setup(opts)
  --   end,
  -- },

  -- -- mini.animate
  -- {
  --   "echasnovski/mini.animate",
  --   config = function()
  --     require("mini.animate").setup({
  --       scroll = {
  --         enable = true,
  --       },
  --     })
  --   end,
  -- },


-- indent-blankline - indentation dots and active scope highlighting
{
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",

    opts = {
        indent = {
            char = "\u{2E31}",
        },

        scope = {
            enabled = true,

            highlight = {
                "RainbowRed",
                "RainbowYellow",
                "RainbowBlue",
                "RainbowOrange",
                "RainbowGreen",
                "RainbowViolet",
                "RainbowCyan",
            },

            include = {
                node_type = {
                    ["*"] = { "*" },
                },
            },
        },
    },

    config = function(_, opts)
        local hooks = require("ibl.hooks")

        -- Define the scope colors.
        hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
            vim.api.nvim_set_hl(0, "RainbowRed", {
                fg = "#E06C75",
            })

            vim.api.nvim_set_hl(0, "RainbowYellow", {
                fg = "#E5C07B",
            })

            vim.api.nvim_set_hl(0, "RainbowBlue", {
                fg = "#61AFEF",
            })

            vim.api.nvim_set_hl(0, "RainbowOrange", {
                fg = "#D19A66",
            })

            vim.api.nvim_set_hl(0, "RainbowGreen", {
                fg = "#98C379",
            })

            vim.api.nvim_set_hl(0, "RainbowViolet", {
                fg = "#C678DD",
            })

            vim.api.nvim_set_hl(0, "RainbowCyan", {
                fg = "#56B6C2",
            })
        end)

        require("ibl").setup(opts)
    end,
},


  -- copy contents from multiple files
  {
    "adia-dev/cpy_buffers.nvim",
    dependencies = {
      telescope,
      plenary,
      "nvim-tree/nvim-web-devicons", -- optional, for file icons
    },
    config = function()
      require("cpy_buffers").setup({})
    end,
  },


    -- DiffBandit 1/1/27
    ----------------------------------------------------------------------------------------------------------
    {
        "CoreyKaylor/diffbandit.nvim",
        build = ":DiffBandit native install",
        cmd = { "DiffBandit", "DiffBanditLaunch" },
        opts = {},
        keys = {
            {
                "<leader>d",
                "<cmd>DiffBandit git<CR>",
                desc = "DiffBandit Git Changes",
            },
        },
    },


})

