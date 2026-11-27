return {
        {
                "lewis6991/gitsigns.nvim",
                event = { "BufReadPre", "BufNewFile" },
                config = function()
                        local gitsigns = require("gitsigns")

                        gitsigns.setup({
                                signs = {
                                        add = { text = "+" },
                                        change = { text = "~" },
                                        delete = { text = "_" },
                                        topdelete = { text = "-" },
                                        changedelete = { text = "~" },
                                },
                                current_line_blame = true,
                                current_line_blame_opts = {
                                        delay = 200,
                                        virt_text_pos = "eol",
                                },
                        })

                        local map = vim.keymap.set
                        map("n", "]c", gitsigns.next_hunk, { desc = "Next git hunk" })
                        map("n", "[c", gitsigns.prev_hunk, { desc = "Prev git hunk" })
                        map("n", "<leader>hp", gitsigns.preview_hunk, { desc = "Preview git hunk" })
                        map("n", "<leader>hs", gitsigns.stage_hunk, { desc = "Stage git hunk" })
                        map("n", "<leader>hr", gitsigns.reset_hunk, { desc = "Reset git hunk" })
                        map("n", "<leader>hu", gitsigns.undo_stage_hunk, { desc = "Undo stage hunk"})
                        map("n", "<leader>hb", gitsigns.toggle_current_line_blame, { desc = "Toggle line blame" })

                        local function set_inline_diff_highlights()
                                vim.api.nvim_set_hl(0, "GitSignsAddLn", { bg = "#1f3d2b" })
                                vim.api.nvim_set_hl(0, "GitSignsChangeLn", { bg = "#1f3d2b" })
                                vim.api.nvim_set_hl(0, "GitSignsDeleteVirtLn", { bg = "#4a2227" })
                                vim.api.nvim_set_hl(0, "GitSignsDeleteLn", { bg = "#4a2227" })
                        end
                        set_inline_diff_highlights()
                        vim.api.nvim_create_autocmd("ColorScheme", { callback = set_inline_diff_highlights })

                        local inline_diff_active = false
                        map("n", "<leader>gi", function()
                                inline_diff_active = not inline_diff_active
                                if inline_diff_active then
                                        local base = vim.fn.system({ "git", "merge-base", "main", "HEAD" }):gsub("%s+$", "")
                                        if vim.v.shell_error ~= 0 or base == "" then
                                                inline_diff_active = false
                                                vim.notify("Could not find merge-base with main", vim.log.levels.ERROR)
                                                return
                                        end
                                        gitsigns.change_base(base, true)
                                else
                                        gitsigns.change_base(nil, true)
                                end
                                gitsigns.toggle_linehl(inline_diff_active)
                                gitsigns.toggle_deleted(inline_diff_active)
                                vim.notify("Inline diff vs main: " .. (inline_diff_active and "on" or "off"))
                        end, { desc = "Toggle inline diff against main" })
                end,
        },
        {
                "sindrets/diffview.nvim",
                cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewToggleFiles" },
                keys = {
                        { "<leader>gm", "<cmd>DiffviewOpen main...HEAD<CR>", desc = "Diff branch against main" },
                },
                config = function()
                        local dv = require("diffview")
                        dv.setup({
                                key_bindings = {
                                        view = { q = "<Cmd>DiffviewClose<CR>" },
                                        file_panel = { q = "<Cmd>DiffviewClose<CR>" },
                                },
                        })
                end,
        },
}
