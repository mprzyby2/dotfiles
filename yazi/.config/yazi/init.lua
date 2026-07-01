function Linemode:tmsu()
	local path = tostring(self._file.url)
	local f = io.popen("tmsu tags '" .. path .. "' 2>/dev/null")
	if not f then
		return ui.Line("")
	end
	local line = f:read("*l") or ""
	f:close()
	local tags = line:match(": (.+)$") or ""
	tags = tags:gsub("^%s+", ""):gsub("%s+$", "")
	if tags == "" then
		return ui.Line("")
	end
	return ui.Line(" [" .. tags .. "]")
end
