-- Yazi startup: plugin setup + UI tweaks.

require("full-border"):setup { set = "rounded" }
require("git"):setup { order = 1500 }
require("smart-enter"):setup { open_multi = true }

-- Linemode: size + modification time (e.g. "4.2K  Nov 27 14:03")
function Linemode:size_and_mtime()
	local time = math.floor(self._file.cha.mtime or 0)
	if time == 0 then
		time = ""
	elseif os.date("%Y", time) == os.date("%Y") then
		time = os.date("%b %d %H:%M", time)
	else
		time = os.date("%b %d  %Y", time)
	end
	local size = self._file:size()
	return string.format("%s  %s", size and ya.readable_size(size) or "-", time)
end

-- Status bar: file owner (user:group) on the right
Status:children_add(function()
	local h = cx.active.current.hovered
	if not h or ya.target_family() ~= "unix" then
		return ""
	end
	return ui.Line {
		ui.Span(ya.user_name(h.cha.uid) or tostring(h.cha.uid)):fg("magenta"),
		":",
		ui.Span(ya.group_name(h.cha.gid) or tostring(h.cha.gid)):fg("magenta"),
		" ",
	}
end, 500, Status.RIGHT)

-- Header: user@host before the path
Header:children_add(function()
	if ya.target_family() ~= "unix" then
		return ""
	end
	return ui.Span(ya.user_name() .. "@" .. ya.host_name() .. ":"):fg("blue")
end, 500, Header.LEFT)

-- Hide the preview pane by default when running inside Neovim
if os.getenv("NVIM") then
	require("toggle-pane"):entry("min-preview")
end
