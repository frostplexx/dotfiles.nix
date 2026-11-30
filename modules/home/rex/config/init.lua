require "utils/floating_term"
require "scratchspace"
require "keybindings"
require "sessionizer"
require "smart_splits"
require "worktree"

rex.set("resume.trust.nvim", {
    command = { "nvim", "-S", rex.match.under("~/.local/state/nvim/sessions") }
})

-- rex.set("resume.trust.pi", {
--     command = {"pi", "--session", rex.match.uuid}
-- })


-- rex.set("resume.trust.ssh", {
--     command = { "ssh", rex.match.any },
--     flags = { ["-A"] = "keep", ["-p"] = { "keep", values = 1 } },
--     detect = true,
-- })
