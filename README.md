Install GLFW development package
```
sudo dnf install glfw-devel
```

Add GLAD dependency to `libs/`
 - language = c/c++
 - gl = version 4.6
 - specification = OpenGL
 - profile = core
 - options = loader


# OpenGL 
OpenGL uses normalized device coordinates: `x`, `y`, `z` range between -1 and 1.

## GPU Buffers

### VBO
Vertices are `(x,y,z)` points + additional vertex data, stored in the *Vertex Buffer Object* memory buffer (`GL_ARRAY_BUFFER`). The buffer includes vertex data such as positions, colors and normals.

### EBO
Triangles can share vertices to avoid duplicating data. The *Element/Index Buffer Object* buffer (`GL_ELEMENT_ARRAY_BUFFER`) store indices for the vertices array about which vertices form triangles. E.g., four vertices form two triangles: `triangle1=(idx_v1,idx_v2,idx_v4)` and `triangle2=(idx_v2, idx_v3, idx_v4)` 

EBO uses `glDrawElements` to draw to screen

### VAO
The instructions for how to interpret the raw data from the VBO and EBO is stored in the *Vertex Array Object* memory buffer. Informations such as where vertices start, how many floats per vertex (usually 3 as in `x`, `y` and `z`), 


#### Shaders

```
layout(location = 0) in vec3 aPos;
layout(location = 1) in vec3 aColor;
layout(location = 2) in vec2 aTexCoord;
```
And `VAO`
```
c.glVertexAttribPointer(0, 3, c.GL_FLOAT, c.GL_FALSE, 8 * @sizeOf(f32), @ptrFromInt(0))                // position
c.glVertexAttribPointer(1, 3, c.GL_FLOAT, c.GL_FALSE, 8 * @sizeOf(f32), @ptrFromInt(3 * @sizeOf(f32))  // color
c.glVertexAttribPointer(2, 3, c.GL_FLOAT, c.GL_FALSE, 8 * @sizeOf(f32), @ptrFromInt(6 * @sizeOf(f32))  // texcoord
```
Vertices where the memory layout looks like this `[x y z | r g b | u v]`
```
const vertices = [_]f32{
    // position        // color          // texcoord
    0.5,  0.5, 0.0,    1.0,  0.0, 0.0,   1.0, 1.0,
    0.5, -0.5, 0.0,    1.0, 0.0, 0.0,    1.0, 1.0,
};
```
If you want to store the data like this instead `[r g b | x y z | u v]`
```
const vertices = [_]f32{
    // color          // position       // texcoord
    1.0, 0.0, 0.0,    0.5,  0.5, 0.0,   1.0, 1.0,
    1.0, 0.0, 0.0,    0.5, -0.5, 0.0,   1.0, 1.0,
};
```
`VAO` would also have to change the interpretation of the data

```
c.glVertexAttribPointer(0, 3, c.GL_FLOAT, c.GL_FALSE, 8 * @sizeOf(f32), @ptrFromInt(3 * @sizeOf(f32))) // position
c.glVertexAttribPointer(1, 3, c.GL_FLOAT, c.GL_FALSE, 8 * @sizeOf(f32), @ptrFromInt(0))                // color
c.glVertexAttribPointer(2, 3, c.GL_FLOAT, c.GL_FALSE, 8 * @sizeOf(f32), @ptrFromInt(6 * @sizeOf(f32))  // texcoord
```

### Shader & Fragment
Vertex shader runs per vertex. Fragment shader runs per fragment/pixel.



## GPU Pipeline

1. Read indices from EBO
2. Read vertices from VBO
    - run vertex shader for each vertex
3. Rasterization: GPU converts triangles into fragments
    - run fragment shader once per fragment/pixel i.e. color each pixel
4. Fragment shader output -> framebuffer
    - `glfwSwapBuffers(window)` render image on screen
