#iChannel0 "file://../res/checker.png"

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord.xy / iResolution.xy;
    vec2 center = vec2(0.5, 0.5);
    vec2 toCenter = uv - center;
    float dist = length(toCenter);

    // Distortion amount : 
    // The distortion is a function of the radial distance L
    float distortionAmount = 0.01 + dist * 0.2 + 0.3 * dist * dist;

    // Calculate offset
    vec2 offset = toCenter * distortionAmount;
    // Equals to
    // vec2 offset = normalize(toCenter)* dist * distortionAmount;

    // Sample the texture with offset
    vec4 color = texture(iChannel0, uv + offset);
    fragColor = color;
}

void main() {
    mainImage(gl_FragColor, gl_FragCoord.xy);
}