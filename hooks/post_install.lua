local cmd = require("cmd")
local file = require("file")
local log = require("log")

function PLUGIN:PostInstall(ctx)
	local install_path = ctx.sdkInfo[PLUGIN.name].path

	local src_dir = install_path
	if not file.exists(file.join_path(install_path, "build.zig")) then
		local entries = cmd.exec("find '" .. install_path .. "' -maxdepth 1 -mindepth 1 -type d")
		for entry in entries:gmatch("[^\n]+") do
			if file.exists(file.join_path(entry, "build.zig")) then
				src_dir = entry
				break
			end
		end
	end

	if not file.exists(file.join_path(src_dir, "build.zig")) then
		error("Could not find build.zig in extracted archive")
	end

	log.info("Building roc from " .. src_dir .. " (this may take a while)")
	cmd.exec("zig build roc", { cwd = src_dir, timeout = 1800 })

	local bin_dir = file.join_path(install_path, "bin")
	cmd.exec("mkdir -p '" .. bin_dir .. "'")

	local roc_binary = file.join_path(src_dir, "zig-out", "bin", "roc")
	local dest_binary = file.join_path(bin_dir, "roc")
	cmd.exec(string.format("cp '%s' '%s'", roc_binary, dest_binary))

	log.info("Building roc_language_server from " .. src_dir .. " (this may take a while)")
	cmd.exec("cargo build -p roc_language_server --release", { cwd = src_dir, timeout = 1800 })

	local lsp_binary = file.join_path(src_dir, "target", "release", "roc_language_server")
	local dest_lsp = file.join_path(bin_dir, "roc_language_server")
	cmd.exec(string.format("cp '%s' '%s'", lsp_binary, dest_lsp))
end
