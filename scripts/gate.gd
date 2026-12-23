extends Area3D

func _ready():
    body_entered.connect(Travel.cross.bind(self))
