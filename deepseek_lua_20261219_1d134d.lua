-- dumb_injector.lua
-- loads and executes an external .lua file inside OBS
-- place this in OBS scripts, set the path in script settings

obs = obslua
bit = require("bit")

injector_path = ""

function script_description()
    return "Dumb Injector — loads and runs an external Lua file inside OBS."
end

function script_properties()
    local props = obs.obs_properties_create()
    obs.obs_properties_add_text(props, "path", "Lua file to inject", obs.OBS_TEXT_DEFAULT)
    return props
end

function script_defaults(settings)
    obs.obs_data_set_default_string(settings, "path", "")
end

function script_update(settings)
    injector_path = obs.obs_data_get_string(settings, "path")
end

function script_load(settings)
    injector_path = obs.obs_data_get_string(settings, "path")

    if injector_path == "" then
        print("[injector] no path set")
        return
    end

    local f, err = io.open(injector_path, "r")
    if not f then
        print("[injector] cannot open: " .. tostring(err))
        return
    end

    local code = f:read("*a")
    f:close()

    local chunk, load_err = loadstring(code, "@" .. injector_path)
    if not chunk then
        print("[injector] compile error: " .. tostring(load_err))
        return
    end

    local ok, run_err = pcall(chunk)
    if not ok then
        print("[injector] runtime error: " .. tostring(run_err))
        return
    end

    print("[injector] loaded: " .. injector_path)
end