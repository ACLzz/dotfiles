local function float(lines)
	vim.lsp.util.open_floating_preview(lines, "rust", {
		border = "rounded",
		title = " Hint ",
		focusable = false,
		close_events = { "CursorMoved", "CursorMovedI", "BufHidden", "InsertCharPre" },
	})
end

local function label_text(h)
	local label = h.label
	if type(label) == "table" then
		label = table.concat(vim.tbl_map(function(p) return p.value end, label))
	end
	return label
end

-- cursor on `)`: hover the function name before the matching `(`
local function show_return_type(bufnr, cur)
	vim.cmd("normal! %")
	local open = vim.api.nvim_win_get_cursor(0)
	vim.api.nvim_win_set_cursor(0, cur)

	if open[1] == cur[1] and open[2] == cur[2] then return end
	if open[2] == 0 then return end

	local params = {
		textDocument = vim.lsp.util.make_text_document_params(bufnr),
		position = { line = open[1] - 1, character = open[2] - 1 },
	}

	vim.lsp.buf_request(bufnr, "textDocument/hover", params, function(err, result)
		if err or not result or not result.contents then
			vim.notify("No hover info", vim.log.levels.INFO)
			return
		end

		local c = result.contents
		local value = c
		if type(c) == "table" then
			value = c.value
					or table.concat(vim.tbl_map(function(x) return type(x) == "table" and x.value or x end, c), "\n")
		end

		local ret = value:match("%->%s*([^\n{]+)")
		float({ "-> " .. (ret and vim.trim(ret) or "()") })
	end)
end

-- cursor on an identifier: show its type hint only
local function show_variable_type(bufnr, cur)
	local line, col = cur[1] - 1, cur[2]
	local params = {
		textDocument = vim.lsp.util.make_text_document_params(bufnr),
		range = {
			start = { line = line, character = 0 },
			["end"] = { line = line + 1, character = 0 },
		},
	}

	vim.lsp.buf_request(bufnr, "textDocument/inlayHint", params, function(err, result)
		local text = vim.api.nvim_buf_get_lines(bufnr, line, line + 1, false)[1] or ""
		local lines = {}

		for _, h in ipairs(result or {}) do
			if h.kind == 1 then
				local stop = h.position.character
				local name = text:sub(1, stop):match("[%w_]+$")
				if name and col >= stop - #name and col < stop then
					table.insert(lines, name .. label_text(h))
				end
			end
		end

		if err or #lines == 0 then
			vim.notify("No type under cursor", vim.log.levels.INFO)
			return
		end
		float(lines)
	end)
end

function show_hints()
	local bufnr = vim.api.nvim_get_current_buf()
	local cur = vim.api.nvim_win_get_cursor(0)
	local ch = vim.api.nvim_get_current_line():sub(cur[2] + 1, cur[2] + 1)

	if ch == ")" then
		show_return_type(bufnr, cur)
	else
		show_variable_type(bufnr, cur)
	end
end
