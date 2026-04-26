#version 330 core

out vec4 FragColor;
in vec3 vertexPos;

void main() {
    FragColor = vec4(vertexPos.x + 0.5, vertexPos.y + 0.5, vertexPos.z + 0.5, 1.0);
}
