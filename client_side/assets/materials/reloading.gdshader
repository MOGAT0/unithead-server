shader_type canvas_item; // This shader is for 2D elements like TextureRect

uniform float speed = 1.0; // Rotation speed multiplier (controls how fast the texture spins)

void fragment() {
    // Compute the current rotation angle using built-in TIME and the speed multiplier
    float rotation = TIME * speed;

    // Move the UV coordinates so that (0.5, 0.5) is the center of the texture
    // This allows us to rotate around the center instead of the top-left corner
    vec2 centered_uv = UV - vec2(0.5);

    // Calculate cosine and sine of the rotation angle for the rotation matrix
    float cos_r = cos(rotation);
    float sin_r = sin(rotation);

    // Build a 2D rotation matrix using two vec2s (required format in Godot 4)
    mat2 rot = mat2(
        vec2(cos_r, -sin_r), // First column
        vec2(sin_r,  cos_r)  // Second column
    );

    // Apply the rotation to the centered UV coordinates
    vec2 rotated_uv = rot * centered_uv;

    // Move the rotated UVs back to the 0–1 range so we can sample the texture
    vec2 final_uv = rotated_uv + vec2(0.5);

    // If the final UV goes outside the texture (0–1 range), discard the pixel
    // This avoids stretching or wrapping artifacts
    if (any(lessThan(final_uv, vec2(0.0))) || any(greaterThan(final_uv, vec2(1.0)))) {
        discard;
    }

    // Sample the texture at the final UV position and apply it to the current pixel
    COLOR = texture(TEXTURE, final_uv) * COLOR;
}