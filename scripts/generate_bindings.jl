#!/usr/bin/env julia
# Copyright 2026 Espen Harlinn
# SPDX-License-Identifier: Apache-2.0

# Regenerates julia/Godot/src/generated/ from native/api/ (fetching the API files first if needed).
# Usage: julia scripts/generate_bindings.jl [--precision=single|double]

const ROOT = normpath(joinpath(@__DIR__, ".."))

using Pkg
Pkg.activate(joinpath(ROOT, "julia", "GodotBindgen"); io = devnull)
Pkg.instantiate(; io = devnull)
using GodotBindgen, JSON

api_dir = joinpath(ROOT, "native", "api")
api_file = joinpath(api_dir, "extension_api.json")
pin = strip(read(joinpath(ROOT, "GODOT_VERSION"), String))
parts = match(r"^(\d+)\.(\d+)(?:\.(\d+))?-(\w+)$", pin)
parts === nothing && error("Invalid GODOT_VERSION: $pin")
expected = (parse(Int, parts[1]), parse(Int, parts[2]), parse(Int, something(parts[3], "0")), parts[4])
function api_matches_pin(path)
    isfile(path) || return false
    header = JSON.parsefile(path)["header"]
    return (header["version_major"], header["version_minor"], header["version_patch"], header["version_status"]) == expected
end
if !api_matches_pin(api_file) || !isfile(joinpath(api_dir, "gdextension_interface.json"))
    run(`$(Base.julia_cmd()) --startup-file=no $(joinpath(@__DIR__, "fetch_api.jl"))`)
end
api_matches_pin(api_file) || error("API does not match GODOT_VERSION $pin; fetch the pinned Godot editor and rerun scripts/fetch_api.jl")

precision = "single"
for arg in ARGS
    m = match(r"^--precision=(single|double)$", arg)
    m === nothing && error("unknown argument: $arg")
    global precision = m[1]
end
println("Generated ", precision, "-precision bindings in ", GodotBindgen.generate(; precision))
