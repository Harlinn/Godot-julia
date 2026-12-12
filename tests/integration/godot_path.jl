# Copyright 2026 Espen Harlinn
# SPDX-License-Identifier: Apache-2.0

# Locating the Godot editor binary for the test runners: GODOT, then .tools/godot/, then `godot` on PATH.

function find_godot(root::AbstractString)
    godot = get(ENV, "GODOT", "")
    isempty(godot) || return godot
    tools = joinpath(root, ".tools", "godot")
    if isdir(tools)
        tag = strip(read(joinpath(root, "GODOT_VERSION"), String))
        for f in readdir(tools; join = true)
            name = basename(f)
            startswith(name, "Godot_v$(tag)_") &&
                occursin(r"(_console\.exe|\.x86_64|\.arm64|\.universal)$", name) && return f
        end
        app = joinpath(tools, "Godot.app", "Contents", "MacOS", "Godot")
        isfile(app) && return app
    end
    path = Sys.which("godot")
    path === nothing && error("Godot not found: set GODOT or put the editor binary in .tools/godot/")
    return path
end
