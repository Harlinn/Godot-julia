#!/usr/bin/env julia
# Copyright 2026 Espen Harlinn
# SPDX-License-Identifier: Apache-2.0

# Regenerates julia/Godot/test/fixtures/math_golden.txt by evaluating math_cases.txt in Godot (GDScript).
# Usage: julia scripts/make_math_golden.jl   (Godot from GODOT, .tools/godot/, or PATH)

const ROOT = normpath(joinpath(@__DIR__, ".."))
const FIXTURES = joinpath(ROOT, "julia", "Godot", "test", "fixtures")

include(joinpath(ROOT, "tests", "integration", "godot_path.jl"))

cases = joinpath(FIXTURES, "math_cases.txt")
golden = joinpath(FIXTURES, "math_golden.txt")
run(`$(find_godot(ROOT)) --headless --path $(joinpath(ROOT, "tests", "golden")) --script res://make_golden.gd -- $cases $golden`)
lines = filter(l -> !startswith(l, "#"), readlines(golden))
bad = filter(l -> endswith(l, "!COMPILE_ERROR"), lines)
isempty(bad) || error("cases that GDScript could not compile:\n" * join(bad, "\n"))
println("Wrote ", length(lines), " golden values to ", relpath(golden, ROOT))
