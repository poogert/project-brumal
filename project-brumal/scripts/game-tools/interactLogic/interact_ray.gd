extends RayCast3D

func _ready() -> void:
    pass


func _process(delta: float):
    if (is_colliding()):
        return

    if (not Input.is_action_just_pressed("interact")):
        return

    var node_target: Node = get_collider()
    var cs_script: Node = find_interactable(target)

    if (cs_script != null):
        cs_script.Interact()
        return

    var gd_script: Node = find_gd_interactable(target)

    if (gd_script != null):
        gd_script.Call("interact")



func find_interactable(target: Node) -> Node:
    if (target == null):
        return target

    if (target.has_method("Interact")):
        return target

    return find_interactable(target.get_parent())



func find_gd_interactable(target: Node) -> Node:
    if (target == null):
        return target

    if ( target.has_method("interact") ):
        return target

    return find_gd_interactable(target.get_parent())
