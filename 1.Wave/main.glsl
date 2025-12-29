#iChannel0 "file://../res/checker.png"

void mainImage(out vec4 fragColor ,  in vec2 fragCoord){
    vec2 uv = fragCoord.xy / iResolution.xy;
    // vec2 center = vec2(0.5, 0.5);
    vec2 center = iMouse.xy / iResolution.xy;

    float dist = distance(uv, center);
    float phase = dist * 50.0 - iTime * 4.0;
    phase = mod(phase, 6.28318530718);  // 2π
    float wave = sin(phase);

    vec2 offset = normalize(uv - center) * wave * 0.05;
    vec4 color = texture(iChannel0, uv+offset);
    fragColor = color;
    // vec3 intensity = color.rgb * (0.5 + 0.5 * wave);
    // intensity = clamp(intensity, 0.0, 1.0);
    // intensity = intensity / (1.0 + intensity); 
    // fragColor = vec4(intensity, 1.0);

}

void main() {
    mainImage(gl_FragColor, gl_FragCoord.xy);
}
