local get_hovered = ya.sync(function()
	local h = cx.active.current.hovered
	if h then
		return tostring(h.url)
	end
end)

return {
	entry = function()
		local path = get_hovered()
		if not path then
			return
		end

		local child = Command("tmsu"):arg("tags"):arg(path):output()

		if not child then
			return
		end

		local tags = child.stdout:gsub("^.-: ", ""):gsub("\n", "")
		if tags == "" then
			tags = "(brak tagów)"
		end

		ya.notify({
			title = "Tagi",
			content = tags,
			timeout = 5,
			level = "info",
		})
	end,
}
