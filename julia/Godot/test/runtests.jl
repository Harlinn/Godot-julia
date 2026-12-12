# Copyright 2026 Espen Harlinn
# SPDX-License-Identifier: Apache-2.0

using Godot
using Test

const REPO_ROOT = normpath(joinpath(@__DIR__, "..", "..", ".."))

@testset "Godot" begin
    @testset "version pin" begin
        pin_file = joinpath(REPO_ROOT, "GODOT_VERSION")
        if isfile(pin_file)
            tag = strip(read(pin_file, String))
            @test VersionNumber(replace(tag, "-stable" => "")) == Godot.GODOT_VERSION
        end
        @test Godot.GODOT_API_VERSION == VersionNumber(Godot.GODOT_VERSION.major, Godot.GODOT_VERSION.minor)
    end

    @testset "pinned editor selection" begin
        locator = joinpath(REPO_ROOT, "tests", "integration", "godot_path.jl")
        if isfile(locator)
            include(locator)
            mktempdir() do root
                write(joinpath(root, "GODOT_VERSION"), "4.8-stable\n")
                tools = joinpath(root, ".tools", "godot")
                mkpath(tools)
                write(joinpath(tools, "Godot_v4.7.2-stable_win64_console.exe"), "")
                expected = joinpath(tools, "Godot_v4.8-stable_win64_console.exe")
                write(expected, "")
                withenv("GODOT" => nothing) do
                    @test find_godot(root) == expected
                end
            end
        end
    end

    include("ffi.jl")
    include("bindings.jl")
    include("builtins.jl")
    include("variant.jl")
    include("runtime.jl")
    include("debugging.jl")
    include("scripts.jl")
    include("export.jl")
    include("async.jl")
    include("reload.jl")
end
