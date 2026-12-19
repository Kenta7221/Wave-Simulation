package wave_sim

import glm "core:math/linalg/glsl"

YAW         :: -90
PITCH       ::  0
SPEED       ::  2.5
SENSITIVITY ::  0.05
ZOOM        ::  45

Camera_Movement :: enum {
    Up,
    Down,
    Forward,
    Backward,
    Right,
    Left
}

Camera :: struct {
    position       : glm.vec3,
    front          : glm.vec3,
    up             : glm.vec3,
    right          : glm.vec3,
    world_up       : glm.vec3,

    yaw            : f32,
    pitch          : f32,

    movement_speed : f32,
    mouse_sens     : f32,
    zoom           : f32
}

init_camera :: proc(
    position       := glm.vec3{0, 4, 0},
    up             := glm.vec3{0, 1, 0},
    yaw            : f32 = YAW,
    pitch          : f32 = PITCH,
    movement_speed : f32 = SPEED,
    mouse_sens     : f32 = SENSITIVITY,
    zoom           : f32 = ZOOM) -> (c: Camera) {
    c.position       = position
    c.world_up       = up
    c.yaw            = yaw
    c.pitch          = pitch
    c.movement_speed = movement_speed
    c.mouse_sens     = mouse_sens
    c.zoom           = zoom

    update_camera_vectors(&c)
    return
}

process_mouse_movement :: proc(c: ^Camera,
                               xoffset, yoffset: f32,
                               constraint_pitch: bool = true) {
    xoffset := xoffset * c.mouse_sens
    yoffset := yoffset * c.mouse_sens

    c.yaw   += xoffset
    c.pitch += yoffset

    if constraint_pitch {
        c.pitch = clamp(c.pitch, -89, 89)
    }

    update_camera_vectors(c)
}

process_keyboard :: proc(c: ^Camera, direction: Camera_Movement, dt: f32) {
    velocity := c.movement_speed * dt
    switch direction {
    case .Up:
        c.position += c.up * velocity
    case .Down:
        c.position -= c.up * velocity
    case .Forward:
        c.position += c.front * velocity
    case .Backward:
        c.position -= c.front * velocity
    case .Right:
        c.position += c.right * velocity
    case .Left:
        c.position -= c.right * velocity
    }
}

process_mouse_scroll :: proc(c: ^Camera, yoffset: f32) {
    c.zoom -= yoffset
    if c.zoom < 1  do c.zoom = 1
    if c.zoom > 45 do c.zoom = 45
}

get_view_matrix :: proc(c: ^Camera) -> glm.mat4 {
    return glm.mat4LookAt(c.position, c.position + c.front, c.up)
}

@(private="file")
update_camera_vectors :: proc(c: ^Camera) {
    front: glm.vec3
    front.x = glm.cos_f32(glm.radians(c.yaw)) * glm.cos_f32(glm.radians(c.pitch))
    front.y = glm.sin_f32(glm.radians(c.pitch))
    front.z = glm.sin_f32(glm.radians(c.yaw)) * glm.cos_f32(glm.radians(c.pitch))
    c.front = glm.normalize_vec3(front)
    
    c.right = glm.normalize_vec3(glm.cross(c.front, c.world_up))
    c.up    = glm.normalize_vec3(glm.cross(c.right, c.front))
}
