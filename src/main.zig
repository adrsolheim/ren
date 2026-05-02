const std = @import("std");
const Io = std.Io;
const c = @cImport({
    @cInclude("glad/glad.h");
    @cInclude("GLFW/glfw3.h");
});
const VertexArray = @import("graphics/opengl/vertex_array.zig").VertexArray;
const Shader = @import("graphics/opengl/shader.zig").Shader;

const SCREEN_WIDTH: u16 = 800;
const SCREEN_HEIGHT: u16 = 450;
const WINDOW_TITLE: [:0]const u8 = "Example";



fn framebufferSizeCallback(_: ?*c.GLFWwindow , width: i32, height: i32) callconv(.c) void {
    c.glViewport(0, 0, width, height);
} 
pub fn main() !void {
    _ = c.glfwInit();
    defer c.glfwTerminate();

    c.glfwWindowHint(c.GLFW_CONTEXT_VERSION_MAJOR, 4);
    c.glfwWindowHint(c.GLFW_CONTEXT_VERSION_MINOR, 6);
    c.glfwWindowHint(c.GLFW_OPENGL_PROFILE, c.GLFW_OPENGL_CORE_PROFILE);

    const window = c.glfwCreateWindow(SCREEN_WIDTH, SCREEN_HEIGHT, WINDOW_TITLE, null, null) orelse return error.NoWindow;
    _ = c.glfwSetFramebufferSizeCallback(window, framebufferSizeCallback);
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
        -0.5, 0.5, 0.0,
        0.0, 1.0, 0.0,
        0.0, -1.0, 0.0
    };
    const indices = [_]u32 {
        0, 1, 3, // first triangle
        1, 2, 3,  // second triangle
        3, 0, 4,  // third triangle
        1, 2, 5,  // second triangle
    };

    var vertex_array: VertexArray = .init(&vertices, &indices); 

    // vertex and fragment shaders
    const vs_src: [*c]const u8 = @embedFile("assets/vertex.glsl");
    const fs_src: [*c]const u8 = @embedFile("assets/fragment.glsl");
    const shader: Shader = try Shader.init(vs_src, fs_src);

    c.glVertexAttribPointer(0, 3, c.GL_FLOAT, c.GL_FALSE, 3 * @sizeOf(f32), @ptrFromInt(0));
    c.glEnableVertexAttribArray(0);

    while (c.glfwWindowShouldClose(window) == 0) {
        c.glfwPollEvents();
        c.glClearColor(0.2, 0.3, 0.4, 1.0);
        c.glClear(c.GL_COLOR_BUFFER_BIT);

        shader.bind();
        vertex_array.bind();
        c.glDrawElements(c.GL_TRIANGLES, indices.len, c.GL_UNSIGNED_INT, @ptrFromInt(0));

        c.glfwSwapBuffers(window);
    }
}
