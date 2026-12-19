package wave_sim

import glsl "core:math/linalg/glsl"
import gl "vendor:OpenGL"
import "vendor:glfw"
import "core:fmt"
import "core:os"

WIDTH :: 1920
HEIGHT :: 1080
TITLE :: "Hello Window"

// Optionally
// Create a second window with sliders for:
// - Position of camera
// - Wireframe mode
// - 

// Refactor a window into a seperate struct
// Implement fully an input mode
// Start making a wave!!!

// I hate it!!!!!!
last_pos    := glsl.vec2{WIDTH / 2, HEIGHT / 2}
first_mouse := true 
camera      : Camera

dt: f32 = 0
last_frame: f32 = 0

main :: proc() {
    glfw.Init();
    glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 3)
    glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 3)
    glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)

    window := glfw.CreateWindow(WIDTH, HEIGHT, TITLE, nil, nil)
    if window == nil {
        fmt.println("Failed to create GLFW window")
        glfw.Terminate()
        os.exit(1)
    }
    defer glfw.Terminate()

    glfw.MakeContextCurrent(window)
    glfw.SetCursorPosCallback(window, mouse_pos_callback)
    glfw.SetScrollCallback(window, scroll_callback)
    glfw.SetInputMode(window, glfw.CURSOR, glfw.CURSOR_DISABLED)
    glfw.SetKeyCallback(window, key_callback)

    gl.load_up_to(3, 3, glfw.gl_set_proc_address)
    gl.Viewport(0, 0, WIDTH, HEIGHT)

    shaderProgram, loaded_ok := gl.load_shaders_file(
        "./shaders/vertex.vs",
        "./shaders/fragment.fs")
    if !loaded_ok {
        fmt.println("Failed to load shader")
        os.exit(1)
    }
    defer gl.DeleteProgram(shaderProgram)

    gl.Enable(gl.DEPTH_TEST)

    input_state_init()

    camera = init_camera()

    plane := init_plane(40, 40, 4)
    defer delete_plane(&plane)

    model := glsl.mat4(1)

    for !glfw.WindowShouldClose(window) {
        curr_frame := cast(f32)glfw.GetTime()
        dt = curr_frame - last_frame
        last_frame = curr_frame

        event_loop(&window, &camera, dt)

        projection := glsl.mat4Perspective(
            glsl.radians(camera.zoom),
            cast(f32)WIDTH / cast(f32)HEIGHT,
            0.1,
            100
        )
        view := get_view_matrix(&camera)

        shaderSetMat4(shaderProgram, "view", view)
        shaderSetMat4(shaderProgram, "projection", projection)
        shaderSetMat4(shaderProgram, "model", model)

		gl.ClearColor(0.1, 0.3, 0.3, 1.0)
		gl.Clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT)

        draw_plane(&plane, shaderProgram)

		glfw.SwapBuffers(window)
		glfw.PollEvents()
	}
}

shaderSetMat4 :: proc(id: u32, name: cstring, mat: glsl.mat4) {
	loc := gl.GetUniformLocation(id, name)
	if loc == -1 {
		fmt.eprintln("Failed to find uniform name {0}", name)
		return
	}

	mat := mat
	gl.UniformMatrix4fv(loc, 1, gl.FALSE, raw_data(&mat))
}
