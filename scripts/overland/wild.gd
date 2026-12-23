@tool
extends "res://scripts/village.gd"

func _ready():
    rng.seed=613
    forest=Node3D.new()
    forest.name="Outlands"
    add_child(forest)
    expand()
