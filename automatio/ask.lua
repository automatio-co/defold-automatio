--- The dialogs, and the file with the answer.
local client = require "automatio.client"

local M = {}
local KEY = "automatio.api_key"
local FOLDER = "/automatio-answers"

local function dialog(title, children, button)
	return editor.ui.show_dialog(editor.ui.dialog({
		title = title,
		width = 620,
		resizable = true,
		content = editor.ui.vertical({
			padding = editor.ui.PADDING.LARGE,
			spacing = editor.ui.SPACING.MEDIUM,
			children = children,
		}),
		buttons = button and {
			editor.ui.dialog_button({ text = "Cancel", cancel = true, result = false }),
			editor.ui.dialog_button({ text = button, default = true, result = true }),
		} or { editor.ui.dialog_button({ text = "Close", cancel = true, default = true, result = true }) },
	}))
end

local function paragraph(text)
	return editor.ui.paragraph({ text = text })
end

local function say(problem)
	dialog("Automatio", { paragraph(problem) })
end

--- Asks for a key, checks it and keeps it encrypted in the preferences of this computer. True when a key is there.
function M.set_key()
	local key = ""
	local saved = dialog("Automatio API Key", {
		paragraph("Make a key at automatio.ai under Integrations, API keys, and switch on agent runs for it. The editor keeps it encrypted in your own preferences, not in the project."),
		editor.ui.string_field({ value = "", on_value_changed = function(text) key = text end }),
	}, "Save")
	key = key:match("^%s*(.-)%s*$")
	if not saved or key == "" then
		return false
	end
	local ok, problem = client.check_key(key)
	if not ok then
		say("The key was not saved. " .. problem)
		return false
	end
	editor.prefs.set(KEY, key)
	return true
end

local function write(question, file, answer)
	local about = file and ("About `" .. file.path .. "`\n\n") or ""
	local text = "> " .. question:gsub("\n", "\n> ") .. "\n\n" .. about .. answer
		.. "\n\n---\n\nAn AI agent at automatio.ai, a large language model with a web search, wrote this on " .. os.date("%Y-%m-%d") .. ". Check the sources.\n"
	local path = FOLDER .. "/" .. os.date("%Y-%m-%d-%H%M%S") .. ".md"
	editor.create_resources({ { path, text } })
	editor.ui.open_resource(path, "html")
	return path
end

--- Asks a question. file is nil or a table with path and text.
function M.ask(file)
	if editor.prefs.get(KEY) == "" and not M.set_key() then
		return
	end
	local question = ""
	local asked = dialog(file and "Ask Automatio About " .. file.path or "Ask Automatio", {
		paragraph("An AI agent at automatio.ai, a large language model with a web search, looks it up. The answer opens as a file in " .. FOLDER .. ", from some seconds to a few minutes later. You can go on working."),
		editor.ui.string_field({ value = "", on_value_changed = function(text) question = text end }),
		paragraph(file and "The text of this file is sent along." or "Only your question is sent, nothing of your project."),
	}, "Ask")
	if not asked or not question:find("%S") then
		return
	end
	print("Automatio is looking: " .. question)
	local answer, problem = client.ask(editor.prefs.get(KEY), client.goal(question, file))
	if answer then
		print("Automatio: the answer is in " .. write(question, file, answer))
	else
		say(problem)
	end
end

return M
