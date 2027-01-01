-- Becomes /routes.editor_script in the tests: opens the dialogs the menus open.
local ask = require "automatio.ask"
local M = {}

local function route(path, run)
	return http.server.route(path, "GET", function()
		local ok, problem = pcall(run)
		return http.server.response(ok and 200 or 500, ok and "done" or tostring(problem))
	end)
end

function M.get_http_server_routes()
	return {
		route("/test/key", function() ask.set_key() end),
		route("/test/ask", function() ask.ask() end),
		route("/test/file", function()
			ask.ask({ path = "/main/player.script", text = editor.get("/main/player.script", "text") })
		end),
		route("/test/open", function() editor.ui.open_resource("/main/player.script") end),
		route("/test/ready", function() assert(editor.prefs.get("automatio.api_key")) end),
	}
end

return M
