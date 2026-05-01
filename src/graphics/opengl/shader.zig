const std = @import("std");
const c = @cImport({
    @cInclude("glad/glad.h");
    @cInclude("GLFW/glfw3.h");
});

pub const ShaderError = error {
    VertexShaderCreationFailed,
    VertexShaderCompilationFailed,
    FragmentShaderCreationFailed,
    FragmentShaderCompilationFailed,
    ProgramCreationFailed,
    ProgramLinkingFailed,
    OpenGLError,
};

pub const Shader = struct {

    id: u32,

    pub fn init(vs_src: [*c]const u8, fs_src: [*c]const u8) ShaderError!Shader {
        // vertex positions, transforms, etc.
        const vs: u32 = c.glCreateShader(c.GL_VERTEX_SHADER);
        if (vs == 0) {
            return ShaderError.VertexShaderCreationFailed;
        }
        errdefer c.glDeleteShader(vs);
            
        c.glShaderSource(vs, 1, &vs_src, null);
        c.glCompileShader(vs);
        var vs_success: i32 = 0;
        c.glGetShaderiv(vs, c.GL_COMPILE_STATUS, &vs_success);
        if (vs_success == 0) {
            var log_info: [512]u8 = undefined;
            c.glGetShaderInfoLog(vs, log_info.len, null, @ptrCast(&log_info));
            std.debug.print("Vertex shader failed to compile: {s}\n", .{log_info});
            return ShaderError.VertexShaderCompilationFailed;
        }

        // implicit rasterization done by GPU automatically..

        // color output on **each pixel** (fragment)
        const fs: u32 = c.glCreateShader(c.GL_FRAGMENT_SHADER);
        if (fs == 0) {
            return ShaderError.FragmentShaderCreationFailed;
        }
        errdefer c.glDeleteShader(fs);
            
        c.glShaderSource(fs, 1, &fs_src, null);
        c.glCompileShader(fs);
        var fs_success: i32 = 0;
        c.glGetShaderiv(fs, c.GL_COMPILE_STATUS, &fs_success);
        if (fs_success == 0) {
            var log_info: [512]u8 = undefined;
            c.glGetShaderInfoLog(fs, log_info.len, null, @ptrCast(&log_info));
            std.debug.print("Fragment shader failed to compile: {s}\n", .{log_info});
            return ShaderError.FragmentShaderCompilationFailed;
        }

        const program = c.glCreateProgram();
        if (program == 0) {
            return ShaderError.ProgramCreationFailed;
        }
        errdefer c.glDeleteProgram(program);

        c.glAttachShader(program, vs);
        c.glAttachShader(program, fs);
        c.glLinkProgram(program);

        var link_success: i32 = 0;
        c.glGetProgramiv(program, c.GL_LINK_STATUS, &link_success);
        if (link_success == 0) {
            var log_info: [512]u8 = undefined;
            c.glGetProgramInfoLog(program, log_info.len, null, @ptrCast(&log_info));
            std.debug.print("Program linking failed: {s}\n", .{log_info});
            return ShaderError.ProgramLinkingFailed;
        }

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
