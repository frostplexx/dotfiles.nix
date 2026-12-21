---@diagnostics disable: undefined-global, unused-local, unused-function
local sessions = require("utils/sessions")

-- Set project dir to be HOME/Projects
local project_dir = os.getenv("HOME") .. "/Projects"


-- Enumerate all subdirectories in the project directory using fd
-- Projects can be stored in the following structures:
--      Projects/<host>/<user>/<repo>
--      Projects/<folder>.local/<repo>
--      Projects/<repo> (this should ne be used but oh well)
local function run_fd(args)
    local result, err = rex.exec({ "fd", table.unpack(args) }, { cwd = project_dir })
    if result ~= nil then
        return result, err
    end
    local user = os.getenv("USER")
    if user then
        return rex.exec({ "/etc/profiles/per-user/" .. user .. "/bin/fd", table.unpack(args) }, { cwd = project_dir })
    end
    return result, err
end

local function enumerate_projects()
    local projects = {}
    local result, err = run_fd(
        { "--type", "d", "--hidden", "-p", ".git/?$", "--max-depth", "4", "." })
    if result then
        for line in result.stdout:gmatch("[^\r\n]+") do
            -- Remove leading ./ and trailing .git from the line
            line = line:gsub("^%./", ""):gsub("%/.git/$", "")
            table.insert(projects, line)
        end
    else
        error("Failed to enumerate projects: " .. err)
    end
    return projects
end


local function project_title(project)
    return (project:gsub("^[^/]*%.[^/]*/", ""))
end


local function project_items()
    local items = {}
    for _, project in ipairs(enumerate_projects()) do
        table.insert(items, {
            id = project,
            title = project_title(project),
            subtitle = "~/Projects/" .. project,
            icon = "folder",
        })
    end
    return items
end


print("Enumerating projects in " .. project_dir)

rex.action({
    name = "session_new_project",
    title = "New Project Session",
    description = "Create a new session for a project",
    keywords = "project session",
    run = function()
        local project, why, detail = rex.ui.pick({
            title = "Jump to...",
            placeholder = "Filter projects",
            items = project_items(),
        })
        if project == nil then
            if why ~= "cancelled" then
                rex.log("warn", "sessionizer: " .. why .. " " .. (detail or ""))
            end
            return
        end

        local project_path = project_dir .. "/" .. project
        print("Selected project: " .. project_path)
        sessions.create({
            label = " " .. project_title(project),
            cwd = project_path,
            flavor = "com.superlogical.terminal.shell",
            log_prefix = "sessionizer",
        })
    end,
})

rex.bind("cmd+o", "session_new_project")
