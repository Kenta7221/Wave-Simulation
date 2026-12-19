#+feature dynamic-literals
package wave_sim

import gl "vendor:OpenGL"
import    "vendor:glfw"
import    "core:math/linalg/glsl"

import    "base:runtime"

KeyPress :: struct {
	current: bool,
	previous: bool
}

Input_State :: struct {
	keys: map[i32]KeyPress,
	wireframe_mode: bool
}

input_handler: Input_State

input_state_init :: proc() {
	input_handler.keys = {
		glfw.KEY_ESCAPE       = {false, false}, // Close window
		glfw.KEY_TAB          = {false, false}, // Enable / Disable wireframe mode
		//glfw.KEY_T            = {false, false}, // Save current camera state
		//glfw.KEY_RIGHT_SHIFT  = {false, false}, // Increase the camera speed
		glfw.KEY_W            = {false, false}, // Move camera forwards
		glfw.KEY_A            = {false, false}, // Move camera backward
		glfw.KEY_S            = {false, false}, // Move camera left
		glfw.KEY_D            = {false, false}, // Move camera right
        glfw.KEY_E            = {false, false}, // Move camera up
		glfw.KEY_Q            = {false, false}, // Move camera down
        //glfw.KEY_LEFT_CONTROL = {false, false}  // Zoom in
	}

    input_handler.wireframe_mode = false
}

event_loop :: proc(window: ^glfw.WindowHandle, camera: ^Camera, dt: f32) {
    for key, &state in input_handler.keys {
		switch key {
		case glfw.KEY_ESCAPE:
			if !state.current do break
			glfw.SetWindowShouldClose(window^, true)
        case glfw.KEY_TAB:
            if !state.current || state.previous do break
            input_handler.wireframe_mode = !input_handler.wireframe_mode

            if input_handler.wireframe_mode {
                gl.PolygonMode(gl.FRONT_AND_BACK, gl.LINE)
            } else {
                gl.PolygonMode(gl.FRONT_AND_BACK, gl.FILL)
            }
        case glfw.KEY_W:
			if !state.current do break
            process_keyboard(camera, Camera_Movement.Forward, dt)
        case glfw.KEY_S:
			if !state.current do break
            process_keyboard(camera, Camera_Movement.Backward, dt)
        case glfw.KEY_A:
			if !state.current do break
            process_keyboard(camera, Camera_Movement.Left, dt)
        case glfw.KEY_D:
			if !state.current do break
            process_keyboard(camera, Camera_Movement.Right, dt)
        case glfw.KEY_E:
			if !state.current do break
            process_keyboard(camera, Camera_Movement.Up, dt)
        case glfw.KEY_Q:
			if !state.current do break
            process_keyboard(camera, Camera_Movement.Down, dt)
        }
    }
}

key_callback :: proc "c" (handle: glfw.WindowHandle, key, scancode, action, mods: i32) {
	if state, ok := input_handler.keys[key]; ok {
		if action == glfw.PRESS {
			state.current = true
		} else if action == glfw.RELEASE {
			state.current = false
		}
		input_handler.keys[key] = state
		return
	}

	context = runtime.default_context()
	key_name := glfw.GetKeyName(key, scancode)
}

mouse_pos_callback :: proc "c" (handle: glfw.WindowHandle, xpos, ypos: f64) {
    xpos: f32 = cast(f32)xpos
    ypos: f32 = cast(f32)ypos

    if first_mouse {
        last_pos.x = xpos;
        last_pos.y = ypos;
        first_mouse = false;
    }

    xoffset := xpos - last_pos.x
    yoffset := last_pos.y - ypos

    last_pos.x = xpos
    last_pos.y = ypos
    
    context = runtime.default_context()
    process_mouse_movement(&camera, xoffset, yoffset)
}

scroll_callback :: proc "c" (handle: glfw.WindowHandle, xoffset, yoffset: f64) {
    context = runtime.default_context()
    process_mouse_scroll(&camera, cast(f32)yoffset)
}
