---@diagnostics disable: undefined-global, unused-local, unused-function
local terminal = "com.superlogical.terminal"

local M = {}

local function app_client_id()
    local clients = rex.call("client.list")
    for _, client in ipairs(clients and clients.clients or {}) do
        if client.info and client.info.kind == "app" and client.connection_state == "connected" then
            return client.client_id
        end
    end
    return nil
end

-- Shows a new session. Needs Remote Control turned on in Rex Settings;
-- the session exists either way.
local function show_session(session_id, log_prefix)
    local app_client = app_client_id()
    local select_err
    if app_client then
        _, select_err = rex.call("client.perform", {
            client_id = app_client,
            action = "session.select",
            args = { session_id = session_id },
        })
    end
    if not app_client or select_err then
        -- When Rex.app dispatched the action itself, queueing it back is enough.
        local queued, queue_err = pcall(rex.client.queue, "session.select", { session_id = session_id })
        if not queued or queue_err then
            rex.log("warn", log_prefix .. ": created session but could not show it: " .. tostring(queue_err))
        end
    end
end

-- Create a session with a single shell block in `cwd`, then focus it.
function M.create(opts)
    local created, err = rex.call("session.create", {
        label = opts.label,
        initial_windows = {
            {
                layout = rex.layout.block({
                    flavor = opts.flavor or terminal .. ".shell",
                    options = { cwd = opts.cwd },
                }),
            },
        },
    })
    if err then
        error(err)
    end
    show_session(created.session_id, opts.log_prefix)
    return created
end

return M
