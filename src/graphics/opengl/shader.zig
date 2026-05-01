const c = @cImport({
    @cInclude("glad/glad.h");
    @cInclude("GLFW/glfw3.h");
});

pub const Shader = struct {

    id: u32,

    pub fn init(vs_src: [*c]const u8, fs_src: [*c]const u8) Shader {
        // vertex positions, transforms, etc.
        const vs: u32 = c.glCreateShader(c.GL_VERTEX_SHADER);
        c.glShaderSource(vs, 1, &vs_src, null);
        c.glCompileShader(vs);

        // implicit rasterization done by GPU automatically..

        // color output on **each pixel** (fragment)
        const fs: u32 = c.glCreateShader(c.GL_FRAGMENT_SHADER);
        c.glShaderSource(fs, 1, &fs_src, null);
        c.glCompileShader(fs);

        const program = c.glCreateProgram();
        c.glAttachShader(program, vs);
        c.glAttachShader(program, fs);
        c.glLinkProgram(program);

        c.glDeleteShader(vs);
        c.glDeleteShader(fs);

        return .{
            .id = program,
        };
    }

    pub fn bind(self: Shader) void {
        c.glUseProgram(self.id);
    }

    pub fn unbind(_: Shader) void {
        c.glUseProgram(0);
    }
};
