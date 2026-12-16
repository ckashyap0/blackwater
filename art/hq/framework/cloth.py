"""Static cloth for export. All distances are metres, at unit object scale."""


def drape_cloth(obj, pins, colliders, frames=28, thickness=.002, *,
                self_collision=True, time_scale=.5, bending=.65):
    """Settle a tailored mesh in place and apply both modifiers, retaining its UVs.

    pins maps vertex indices to weights. The caller owns the linked mesh objects
    and any existing collision modifiers. Only the supplied colliders participate.
    """
    if not pins or frames < 2 or thickness <= 0:
        raise ValueError('Cloth needs pins, at least two frames and positive thickness')
    scene = bpy.context.scene
    previous = scene.frame_current
    layers = {uv.name for uv in obj.data.uv_layers}
    group = obj.vertex_groups.new(name='DrapePins')
    group_name = group.name
    collision_set = bpy.data.collections.new('DrapeCollision')
    created = []
    try:
        scene.frame_set(1)
        for index, weight in pins.items():
            group.add([index], weight, 'REPLACE')
        for other in colliders:
            collision_set.objects.link(other)
            if not any(m.type == 'COLLISION' for m in other.modifiers):
                created.append((other, other.modifiers.new('DrapeContact', 'COLLISION')))
                other.collision.thickness_outer = .002
        sim = obj.modifiers.new('Settle', 'CLOTH')
        cloth = sim.settings
        cloth.vertex_group_mass = group.name
        cloth.quality = 8
        cloth.time_scale = time_scale
        cloth.mass = .018
        cloth.air_damping = 5
        cloth.tension_stiffness = cloth.compression_stiffness = 45
        cloth.shear_stiffness = 22
        cloth.bending_stiffness = bending
        contact = sim.collision_settings
        contact.collection = collision_set
        contact.use_collision = bool(colliders)
        contact.distance_min = max(.002, thickness)
        contact.use_self_collision = self_collision
        contact.self_distance_min = max(.0035, thickness * 1.6)
        contact.collision_quality = 4
        sim.point_cache.frame_start = 1
        sim.point_cache.frame_end = frames
        set_mode([obj], 'OBJECT')
        for frame in range(1, frames + 1):
            scene.frame_set(frame)
        for modifier in (sim, obj.modifiers.new('Cloth backing', 'SOLIDIFY')):
            if modifier.type == 'SOLIDIFY':
                modifier.thickness = thickness
                modifier.offset = -1
                modifier.use_rim = True
            if 'FINISHED' not in bpy.ops.object.modifier_apply(modifier=modifier.name):
                raise RuntimeError('Failed to apply cloth to ' + obj.name)
        for face in obj.data.polygons:
            face.use_smooth = True
        if not layers.issubset({uv.name for uv in obj.data.uv_layers}):
            raise RuntimeError('Cloth modifier lost UVs on ' + obj.name)
        return obj
    finally:
        for other, modifier in created:
            other.modifiers.remove(modifier)
        bpy.data.collections.remove(collision_set)
        if group_name in obj.vertex_groups:
            obj.vertex_groups.remove(obj.vertex_groups[group_name])
        scene.frame_set(previous)


