const std = @import("std");
const Io = std.Io;
const c = @cImport({
    @cInclude("glad/glad.h");
    @cInclude("GLFW/glfw3.h");
});
const VertexArray = @import("graphics/opengl/vertex_array.zig").VertexArray;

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

    // counter-clockwise square
    const vertices = [_]f32 {
        0.5, 0.5, 0.0,
        0.5, -0.5, 0.0,
        -0.5, -0.5, 0.0,
        -0.5, 0.5, 0.0
    };
    const indices = [_]u32 {
        0, 1, 3, // first triangle
        1, 2, 3  // second triangle
    };

    var vertex_array: VertexArray = .init(&vertices, &indices); 

    //var vao: u32 = 0;
    //c.glGenVertexArrays(1, &vao);

    //var vbo: u32 = 0;
    //c.glGenBuffers(1, &vbo);

    //var ebo: u32 = 0;
    //c.glGenBuffers(1, &ebo);
    
    // vertex shader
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

    // bind data to gpu
    //c.glBindVertexArray(vao);
    //c.glBindBuffer(c.GL_ARRAY_BUFFER, vbo);
    //c.glBufferData(c.GL_ARRAY_BUFFER, @sizeOf(f32) * 18, &vertices, c.GL_STATIC_DRAW);

    //c.glBindBuffer(c.GL_ELEMENT_ARRAY_BUFFER, ebo);
    //c.glBufferData(c.GL_ELEMENT_ARRAY_BUFFER, @sizeOf(f32) * 6, &indices, c.GL_STATIC_DRAW);

    c.glVertexAttribPointer(0, 3, c.GL_FLOAT, c.GL_FALSE, 3 * @sizeOf(f32), @ptrFromInt(0));
    c.glEnableVertexAttribArray(0);

    while (c.glfwWindowShouldClose(window) == 0) {
        c.glfwPollEvents();
        c.glClearColor(0.2, 0.3, 0.4, 1.0);
        c.glClear(c.GL_COLOR_BUFFER_BIT);

        c.glUseProgram(program);
        vertex_array.bind();
        //c.glBindVertexArray(vao);
        c.glDrawElements(c.GL_TRIANGLES, 6, c.GL_UNSIGNED_INT, @ptrFromInt(0));

        c.glfwSwapBuffers(window);
    }
}
