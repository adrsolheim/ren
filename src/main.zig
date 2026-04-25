const std = @import("std");
const Io = std.Io;
const c = @cImport({
    @cInclude("glad/glad.h");
    @cInclude("GLFW/glfw3.h");
});


const SCREEN_WIDTH: u16 = 800;
const SCREEN_HEIGHT: u16 = 450;
const WINDOW_TITLE: [:0]const u8 = "Example";

pub fn main() !void {
    _ = c.glfwInit();
    defer c.glfwTerminate();

    c.glfwWindowHint(c.GLFW_CONTEXT_VERSION_MAJOR, 4);
    c.glfwWindowHint(c.GLFW_CONTEXT_VERSION_MINOR, 6);
    c.glfwWindowHint(c.GLFW_OPENGL_PROFILE, c.GLFW_OPENGL_CORE_PROFILE);

    const window = c.glfwCreateWindow(SCREEN_WIDTH, SCREEN_HEIGHT, WINDOW_TITLE, null, null) orelse return error.NoWindow;
    c.glfwMakeContextCurrent(window);

        if (c.gladLoadGLLoader(@ptrCast(&c.glfwGetProcAddress)) == 0) {
        return error.GladFailed;
    }

    std.debug.print("{s}\n", .{
        c.glGetString(c.GL_VERSION),
    });

    const vertices: [3][3]f32 = .{
        .{-0.5, -0.5, 0.0},
        .{0.5, -0.5, 0.0},
        .{0.0, 0.5, 0.0}
    };

    var vao: u32 = 0;
    c.glGenVertexArrays(1, &vao);

    var vbo: u32 = 0;
    c.glGenBuffers(1, &vbo);
    
    // position/transform on each vertex
    const vs_src: [*c]const u8 = @embedFile("assets/vertex.glsl");
    const vs: u32 = c.glCreateShader(c.GL_VERTEX_SHADER);
    c.glShaderSource(vs, 1, &vs_src, null);
    c.glCompileShader(vs);

    // color output on **each pixel**
    const fs_src: [*c]const u8 = @embedFile("assets/fragment.glsl");
    const fs: u32 = c.glCreateShader(c.GL_FRAGMENT_SHADER);
    c.glShaderSource(fs, 1, &fs_src, null);
    c.glCompileShader(fs);

    const program = c.glCreateProgram();
    c.glAttachShader(program, vs);
    c.glAttachShader(program, fs);
    c.glLinkProgram(program);

    // no longer necessary
    c.glDeleteShader(vs);
    c.glDeleteShader(fs);

    while (c.glfwWindowShouldClose(window) == 0) {
        c.glfwPollEvents();
        c.glClearColor(0.2, 0.3, 0.4, 1.0);
        c.glClear(c.GL_COLOR_BUFFER_BIT);

        c.glBindVertexArray(vao);
        c.glBindBuffer(c.GL_ARRAY_BUFFER, vbo);
        c.glBufferData(c.GL_ARRAY_BUFFER, @sizeOf(f32) * 9, &vertices, c.GL_STATIC_DRAW);

        c.glVertexAttribPointer(0, 3, c.GL_FLOAT, 3 * @sizeOf(f32), 0, @ptrFromInt(0));
        c.glEnableVertexAttribArray(0);

        c.glUseProgram(program);
        c.glBindVertexArray(vao);
        c.glDrawArrays(c.GL_TRIANGLES, 0, 3);

        c.glfwSwapBuffers(window);
    }
}
