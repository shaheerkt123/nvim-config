local OPEN_TO_CLOSE = { ["("] = ")", ["["] = "]", ["{"] = "}" }
local CLOSE_CHARS = { [")"] = true, ["]"] = true, ["}"] = true }
local QUOTE_CHARS = { ["'"] = true, ['"'] = true, ["`"] = true }
local TAB_KEY = vim.api.nvim_replace_termcodes("<Tab>", true, false, true)

local function has_closing_quote(line, start_idx, quote)
	local i = start_idx + 1
	local len = #line
	while i <= len do
		local c = line:sub(i, i)
		if c == "\\" then
			i = i + 2
		elseif c == quote then
			return true
		else
			i = i + 1
		end
	end
	return false
end

local function is_opening_quote(line, idx, ch)
	if ch == "'" then
		local prev = idx > 1 and line:sub(idx - 1, idx - 1) or ""
		local next_ch = idx < #line and line:sub(idx + 1, idx + 1) or ""
		if prev:match("%w") and next_ch:match("%w") then
			return false
		end
		if vim.bo.filetype == "rust" and next_ch ~= "\\" and line:sub(idx + 2, idx + 2) ~= "'" then
			return false
		end
	end
	return has_closing_quote(line, idx, ch)
end

local function pop_matching(stack, close_char, stop_at_quote)
	for j = #stack, 1, -1 do
		if stop_at_quote and not stack[j].in_quote then
			return false
		end
		if stack[j].close == close_char and (stop_at_quote or not stack[j].in_quote) then
			while #stack >= j do
				table.remove(stack)
			end
			return true
		end
	end
	return false
end

local function find_tabout_targets(line, col)
	local stack = {}
	local in_quote = nil
	local depth_at_cursor = nil
	local last_close = nil
	local next_close = nil

	local function record_cursor(idx)
		if idx == col then
			depth_at_cursor = #stack
		end
	end

	record_cursor(0)

	local i = 1
	local len = #line
	while i <= len do
		local ch = line:sub(i, i)
		if in_quote then
			if ch == "\\" then
				record_cursor(i)
				i = i + 1
				record_cursor(i)
			elseif ch == in_quote then
				in_quote = nil
				pop_matching(stack, ch, false)
				if i <= col then
					last_close = i
				elseif next_close == nil and depth_at_cursor and #stack < depth_at_cursor then
					next_close = i
				end
				record_cursor(i)
			else
				local close = OPEN_TO_CLOSE[ch]
				if close then
					stack[#stack + 1] = { close = close, in_quote = true }
				elseif CLOSE_CHARS[ch] and pop_matching(stack, ch, true) then
					if i <= col then
						last_close = i
					elseif next_close == nil and depth_at_cursor and #stack < depth_at_cursor then
						next_close = i
					end
				end
				record_cursor(i)
			end
		else
			if QUOTE_CHARS[ch] and is_opening_quote(line, i, ch) then
				in_quote = ch
				stack[#stack + 1] = { close = ch, in_quote = false }
			else
				local close = OPEN_TO_CLOSE[ch]
				if close then
					stack[#stack + 1] = { close = close, in_quote = false }
				elseif CLOSE_CHARS[ch] then
					local matched = pop_matching(stack, ch, false)
					if i <= col then
						last_close = i
					elseif next_close == nil and (not matched or (depth_at_cursor and #stack < depth_at_cursor)) then
						next_close = i
					end
				end
			end
			record_cursor(i)
		end
		i = i + 1
	end

	return next_close, last_close
end

local function tabout(forward)
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local line = vim.api.nvim_get_current_line()

	if forward and (vim.bo.buftype ~= "" or line:sub(1, col):match("^%s*$")) then
		vim.api.nvim_feedkeys(TAB_KEY, "in", false)
		return
	end

	local next_close, last_close = find_tabout_targets(line, col)
	if forward then
		if next_close then
			vim.api.nvim_win_set_cursor(0, { row, next_close })
		else
			vim.api.nvim_feedkeys(TAB_KEY, "in", false)
		end
	elseif last_close and vim.bo.buftype == "" then
		vim.api.nvim_win_set_cursor(0, { row, last_close - 1 })
	end
end

return {
	"windwp/nvim-autopairs",
	opts = {
		check_ts = true,
	},
	config = function(_, opts)
		require("nvim-autopairs").setup(opts)

		local cmp_ok, cmp = pcall(require, "cmp")
		if cmp_ok then
			cmp.event:on("confirm_done", require("nvim-autopairs.completion.cmp").on_confirm_done())
		end

		vim.keymap.set("i", "<Tab>", function()
			tabout(true)
		end, { desc = "Tabout forward" })

		vim.keymap.set("i", "<S-Tab>", function()
			tabout(false)
		end, { desc = "Tabout backward (before closing delimiter)" })
	end,
}
