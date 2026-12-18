package wave_simulation

import glm "core:math/linalg/glsl"
import gl "vendor:OpenGL"
import "vendor:glfw"
import "core:fmt"
import "core:os"
import "base:runtime"

WIDTH :: 1920
HEIGHT :: 1080
TITLE :: "Hello Window"

// Up and down keyboard movement
// Change cube into a plane
// Dynamic way to seperate into more verticies
// Make a wave - YAY!!!

// I hate it!!!!!!
last_pos    := glm.vec2{WIDTH / 2, HEIGHT / 2}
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
    glfw.MakeContextCurrent(window)
    glfw.SetCursorPosCallback(window, mouse_pos_callback)
    glfw.SetScrollCallback(window, scroll_callback)
    glfw.SetInputMode(window, glfw.CURSOR, glfw.CURSOR_DISABLED)
    
    gl.load_up_to(3, 3, glfw.gl_set_proc_address)
    gl.Viewport(0, 0, WIDTH, HEIGHT)

    shaderProgram, loaded_ok := gl.load_shaders_file(
        "./shaders/vertex.vs",
        "./shaders/fragment.fs")
    if !loaded_ok {
        fmt.println("Failed to load shader")
        os.exit(1)
    }
    gl.Enable(gl.DEPTH_TEST)

    camera = init_camera()

    vertices := [?]f32 {
            -0.5, -0.5, -0.5,  1.0, 0.0, 0.0, // 0: Red
        0.5, -0.5, -0.5,  0.0, 1.0, 0.0, // 1: Green
        0.5,  0.5, -0.5,  0.0, 0.0, 1.0, // 2: Blue
        -0.5,  0.5, -0.5,  1.0, 1.0, 0.0, // 3: Yellow

        // Index 4..7: ront ace (z = +0.5)
        -0.5, -0.5,  0.5,  1.0, 0.0, 1.0, // 4: Magenta
        0.5, -0.5,  0.5,  0.0, 1.0, 1.0, // 5: Cyan
        0.5,  0.5,  0.5,  1.0, 1.0, 1.0, // 6: White
        -0.5,  0.5,  0.5,  0.2, 0.2, 0.2  // 7: Dark gray
	}

    indices := [?]u32 {
        // Back face
        0, 1, 2,  2, 3, 0,
        // Front face
        4, 5, 6,  6, 7, 4,
        // Left face
        7, 3, 0,  0, 4, 7,
        // Right face
        6, 2, 1,  1, 5, 6,
        // Bottom face
        0, 1, 5,  5, 4, 0,
        // Top face
        3, 2, 6,  6, 7, 3
    };

    VBO, VAO, EBO: u32
	gl.GenVertexArrays(1, &VAO)
	gl.GenBuffers(1, &VBO)
    gl.GenBuffers(1, &EBO)

	gl.BindVertexArray(VAO)

	gl.BindBuffer(gl.ARRAY_BUFFER, VBO)
	gl.BufferData(gl.ARRAY_BUFFER, size_of(vertices), raw_data(&vertices), gl.STATIC_DRAW)

    gl.BindBuffer(gl.ELEMENT_ARRAY_BUFFER, EBO)
    gl.BufferData(gl.ELEMENT_ARRAY_BUFFER, size_of(indices), raw_data(&indices), gl.STATIC_DRAW)

	gl.VertexAttribPointer(0, 3, gl.FLOAT, gl.FALSE, 6 * size_of(f32), 0)
	gl.EnableVertexAttribArray(0)

	gl.VertexAttribPointer(1, 3, gl.FLOAT, gl.FALSE, 6 * size_of(f32), 3 * size_of(f32))
	gl.EnableVertexAttribArray(1)

    for !glfw.WindowShouldClose(window) {
        curr_frame := cast(f32)glfw.GetTime()
        dt = curr_frame - last_frame
        last_frame = curr_frame

        process_input(window)

        projection := glm.mat4Perspective(
            glm.radians(camera.zoom),
            cast(f32)WIDTH / cast(f32)HEIGHT,
            0.1,
            100
        )
        model := glm.mat4(1)
        view := get_view_matrix(&camera)

        shaderSetMat4(shaderProgram, "view", view)
        shaderSetMat4(shaderProgram, "projection", projection)
        shaderSetMat4(shaderProgram, "model", model)

		gl.ClearColor(0.1, 0.3, 0.3, 1.0)
		gl.Clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT)

		gl.UseProgram(shaderProgram)
        gl.BindVertexArray(VAO);
        gl.DrawElements(gl.TRIANGLES, 36, gl.UNSIGNED_INT, nil);
        gl.BindVertexArray(0);

		glfw.SwapBuffers(window)
		glfw.PollEvents()
	}

	gl.DeleteVertexArrays(1, &VAO)
	gl.DeleteBuffers(1, &VBO)
	gl.DeleteProgram(shaderProgram)

	glfw.Terminate()
}

shaderSetMat4 :: proc(id: u32, name: cstring, mat: glm.mat4) {
	loc := gl.GetUniformLocation(id, name)
	if loc == -1 {
		fmt.eprintln("Failed to find uniform name {0}", name)
		return
	}

	mat := mat
	gl.UniformMatrix4fv(loc, 1, gl.FALSE, raw_data(&mat))
}

process_input :: proc (handle: glfw.WindowHandle) {
    if glfw.GetKey(handle, glfw.KEY_ESCAPE) == glfw.PRESS {
		glfw.SetWindowShouldClose(handle, true)
	}
    else if (glfw.GetKey(handle, glfw.KEY_W) == glfw.PRESS) {
        process_keyboard(&camera, Camera_Movement.Forward, dt)
    }
    else if (glfw.GetKey(handle, glfw.KEY_S) == glfw.PRESS) {
        process_keyboard(&camera, Camera_Movement.Backward, dt)
    }
    else if (glfw.GetKey(handle, glfw.KEY_D) == glfw.PRESS) {
        process_keyboard(&camera, Camera_Movement.Right, dt)
    }
    else if (glfw.GetKey(handle, glfw.KEY_A) == glfw.PRESS) {
        process_keyboard(&camera, Camera_Movement.Left, dt)
    }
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
