const c = @cImport({
    @cInclude("glad/glad.h");
    @cInclude("GLFW/glfw3.h");
});

const VertexBuffer = @import("buffer.zig").VertexBuffer;
const IndexBuffer = @import("buffer.zig").IndexBuffer;

pub const VertexArray = struct {
    id: u32,
    vbo: VertexBuffer,
    ebo: IndexBuffer,

    pub fn init(vertices: []const f32, indices: []const u32) VertexArray {
        var vao: u32 = 0;
        c.glGenVertexArrays(1, &vao);
        c.glBindVertexArray(vao);

        return .{
            .id = vao,
            .vbo = .init(vertices),
            .ebo = .init(indices),
        };
    }

    pub fn bind(self: VertexArray) void {
        c.glBindVertexArray(self.id);
    }

    pub fn unbind(_: VertexArray) void {
        c.glBindVertexArray(0);
    }
};
