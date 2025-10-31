local M = {}

local state = {}

function M.setup(opts)
	opts = opts or {}
	state.token = opts.token
end

function M.capture(args, opts)
	local line = vim.fn.line(".")
	local content = vim.api.nvim_buf_get_lines(0, line - 1, line, false)
	print(content[1])
	for k, v in pairs(content) do
		print(k .. " = " .. v)
	end
	local curl = require("plenary.curl")

	local json = {
		date = "2025-10-31",
		minutes = 0,
		description = content[1],
	}

	local res = curl.post("https://api.nokotime.com/v2/entries", {
		body = vim.fn.json_encode(json),
		headers = {
			content_type = "application/json",
			x_nokotoken = state.token,
		},
	})
	print(res.status)
	print(res.body)
	print(vim.fn.json_decode(res.body))
end

---@class Subcommand
---@field exec fun(args:string[], opts: table) The command implementation
---@field complete? fun(subcmd_arg_lead: string): string[] (optional) Command completions callback, taking the lead of the subcommand's arguments

---@type table<string, Subcommand>
local subcommand_tbl = {
	capture = {
		exec = M.capture,
		-- Impliementation (args is a list of strings)
		-- This subcommand has no completions
	},
}

---@param opts table :h lua-guide-commands-create
function M.command(opts)
	local fargs = opts.fargs
	local subcommand_key = fargs[1]
	-- Get the subcommand's arguments, if any
	local args = #fargs > 1 and vim.list_slice(fargs, 2, #fargs) or {}
	local subcommand = subcommand_tbl[subcommand_key]
	if not subcommand then
		vim.notify("Rocks: Unknown command: " .. subcommand_key, vim.log.levels.ERROR)
		return
	end
	-- Invoke the subcommand
	subcommand.exec(args, opts)
end

function M.complete(arg_lead, cmdline)
	print("Completing" .. arg_lead .. cmdline)
	local subcmd_key, subcmd_arg_lead = cmdline:match("^['<,'>]*Nokotime[!]*%s(%S+)%s(.*)$")
	if subcmd_key and subcmd_arg_lead and subcommand_tbl[subcmd_key] and subcommand_tbl[subcmd_key].complete then
		-- The subcommand has completions. Return them.
		return subcommand_tbl[subcmd_key].complete(subcmd_arg_lead)
	end
	-- Check if cmdline is a subcommand
	if cmdline:match("^['<,'>]*Nokotime[!]*%s+%w*$") then
		-- Filter subcommands that match
		local subcommand_keys = vim.tbl_keys(subcommand_tbl)
		return vim.iter(subcommand_keys)
			:filter(function(key)
				return key:find(arg_lead) ~= nil
			end)
			:totable()
	end
end

return M
