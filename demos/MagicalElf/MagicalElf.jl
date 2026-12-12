# Copyright 2026 Espen Harlinn
# SPDX-License-Identifier: Apache-2.0

using Godot

@godot_class mutable struct MagicalElf <: Node3D
    time::Float64 = 0.0
    paused::Bool = false
    mode::Int64 = 0
    dancer::Union{Nothing, Node3D} = nothing
    fireball::Union{Nothing, Node3D} = nothing
    rocket::Union{Nothing, Node3D} = nothing
    magic_a::Union{Nothing, Node3D} = nothing
    magic_b::Union{Nothing, Node3D} = nothing
end

function Godot._ready(self::MagicalElf)
    self.dancer = get_node(Node3D, self, "Dancer")
    self.fireball = get_node(Node3D, self, "Fireball")
    self.rocket = get_node(Node3D, self, "Rocket")
    self.magic_a = get_node(Node3D, self, "MagicA")
    self.magic_b = get_node(Node3D, self, "MagicB")
    apply_mode(self)
end

function Godot._process(self::MagicalElf, delta::Float64)
    self.paused && return
    self.time += delta
    t = self.time

    # The character is a deliberately flat, illustrated sprite in a 3D stage.
    self.dancer.position = Vector3(0.18 * sin(1.7t), 2.43 + 0.12 * sin(3.4t), 0)
    self.dancer.rotation = Vector3(0, 0.12 * sin(0.85t), 0.075 * sin(1.7t))

    self.fireball.position = Vector3(-3.1 + 1.15 * sin(0.9t), 2.4 + 0.8 * cos(1.8t), 0.6 * sin(0.9t))
    self.rocket.position = Vector3(3.0 + 1.05 * sin(0.65t), 2.45 + 1.55 * sin(1.3t), 0.5 * cos(0.65t))
    self.rocket.rotation = Vector3(0, 0, -0.35 * cos(1.3t))
    self.magic_a.position = Vector3(1.6 * cos(1.8t), 2.1 + 0.85 * sin(3.6t), 0.9 * sin(1.8t))
    self.magic_b.position = Vector3(1.85 * cos(1.8t + pi), 2.5 + 0.85 * sin(3.6t + pi), 0.9 * sin(1.8t + pi))
end

function apply_mode(self::MagicalElf)
    for (node, active) in ((self.fireball, self.mode in (0, 1)), (self.rocket, self.mode in (0, 2)),
                           (self.magic_a, self.mode in (0, 3)), (self.magic_b, self.mode in (0, 3)))
        trail = get_node(Trail3D, node, "Trail")
        set_visible(node, active)
        set_emitting(trail, active)
    end
    labels = ("ALL SPELLS", "FIREBALL", "ROCKET", "MAGICAL TWIRLS")
    set_text(get_node(Label, self, "Overlay/Mode"), labels[self.mode + 1])
end

function show_all(self::MagicalElf)
    self.mode = 0
    apply_mode(self)
end

function show_fire(self::MagicalElf)
    self.mode = 1
    apply_mode(self)
end

function show_rocket(self::MagicalElf)
    self.mode = 2
    apply_mode(self)
end

function show_magic(self::MagicalElf)
    self.mode = 3
    apply_mode(self)
end

function toggle_pause(self::MagicalElf)
    self.paused = !self.paused
    set_text(get_node(Button, self, "Overlay/Controls/Pause"), self.paused ? "RESUME" : "PAUSE")
end

function reset_trails(self::MagicalElf)
    for node in (self.fireball, self.rocket, self.magic_a, self.magic_b)
        Godot.clear(get_node(Trail3D, node, "Trail"))
    end
end
