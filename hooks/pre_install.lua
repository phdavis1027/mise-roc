function PLUGIN:PreInstall(ctx)
	return {
		version = ctx.version,
		url = "https://github.com/roc-lang/roc/archive/" .. ctx.version .. ".tar.gz",
	}
end
