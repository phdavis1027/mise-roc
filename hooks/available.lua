local http = require("http")
local json = require("json")

function PLUGIN:Available(ctx)
	local resp = http.get({
		url = "https://api.github.com/repos/roc-lang/roc/tags?per_page=100",
	})
	local tags = json.decode(resp.body)
	local versions = {}
	for _, tag in ipairs(tags) do
		table.insert(versions, { version = tag.name })
	end
	return versions
end
