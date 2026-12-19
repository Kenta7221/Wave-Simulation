package wave_sim

import gl "vendor:OpenGL"
import "core:math/linalg/glsl"

Plane :: struct {
    vbo: u32,
    vao: u32,
    ebo: u32,
    squares: [dynamic][4]glsl.vec3,
    indices: [dynamic]u32
}

init_plane :: proc(width, height: f32, subdiv: u32 = 1) -> (p: Plane)  {
    if subdiv < 2 || subdiv % 2 != 0 {
        return
    }

    squares := make([dynamic][4]glsl.vec3, subdiv)
    indices := make([dynamic]u32, subdiv * 6)

    sub_length: f32 = width / cast(f32)subdiv

    row_len := subdiv / 2
    start_edge := glsl.vec3{0, -4, 0}
    for i in 0..< subdiv {
        // X coord
        squares[i][0].x += start_edge.x 
        squares[i][2].x += start_edge.x
        squares[i][1].x += start_edge.x + sub_length
        squares[i][3].x += start_edge.x + sub_length

        // Z coord
        squares[i][0].z += start_edge.z
        squares[i][1].z += start_edge.z
        squares[i][2].z += start_edge.z + sub_length
        squares[i][3].z += start_edge.z + sub_length

        start_edge.x += sub_length
        if (i + 1) % row_len == 0 {
            start_edge.x = 0
            start_edge.z += sub_length
        }

        v_base := u32(i * 4)
        i_base := i * 6
        indices[i_base + 0] = v_base + 0
        indices[i_base + 1] = v_base + 2
        indices[i_base + 2] = v_base + 1
        indices[i_base + 3] = v_base + 1
        indices[i_base + 4] = v_base + 2
        indices[i_base + 5] = v_base + 3
    }
    p.squares = squares
    p.indices = indices

    gl.GenVertexArrays(1, &p.vao)
	gl.GenBuffers(1, &p.vbo)
    gl.GenBuffers(1, &p.ebo)
    
    gl.BindVertexArray(p.vao)

	gl.BindBuffer(gl.ARRAY_BUFFER, p.vbo)
	gl.BufferData(
        gl.ARRAY_BUFFER,
        len(squares) * size_of(squares[0]),
        raw_data(squares),
        gl.STATIC_DRAW
    )

    gl.BindBuffer(gl.ELEMENT_ARRAY_BUFFER, p.ebo)
    gl.BufferData(
        gl.ELEMENT_ARRAY_BUFFER,
        len(indices) * size_of(indices[0]),
        raw_data(indices),
        gl.STATIC_DRAW
    )

	gl.VertexAttribPointer(0, 3, gl.FLOAT, gl.FALSE, 3 * size_of(f32), 0)
	gl.EnableVertexAttribArray(0)

    return
}

draw_plane :: proc(p: ^Plane, shader: u32) {
    gl.UseProgram(shader)
    gl.BindVertexArray(p.vao);
    gl.DrawElements(gl.TRIANGLES, 36, gl.UNSIGNED_INT, nil);
    gl.BindVertexArray(0);
}

delete_plane :: proc(p: ^Plane) {
    gl.DeleteVertexArrays(1, &p.vao)
	gl.DeleteBuffers(1, &p.vbo)
	gl.DeleteBuffers(1, &p.ebo)

    delete(p.squares)
    delete(p.indices)
}
