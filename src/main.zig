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

    const window = c.glfwCreateWindow(SCREEN_WIDTH, SCREEN_HEIGHT, WINDOW_TITLE, null, null) orelse return error.NoWindow;
    c.glfwMakeContextCurrent(window);

        if (c.gladLoadGLLoader(@ptrCast(&c.glfwGetProcAddress)) == 0) {
        return error.GladFailed;
    }

    std.debug.print("{s}\n", .{
        c.glGetString(c.GL_VERSION),
    });

    while (c.glfwWindowShouldClose(window) == 0) {
        c.glClearColor(0.2, 0.3, 0.4, 1.0);
        c.glClear(c.GL_COLOR_BUFFER_BIT);

        c.glfwSwapBuffers(window);
        c.glfwPollEvents();
    }
}
