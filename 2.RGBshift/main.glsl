#iChannel0 "file://../res/checker.png"

// Chromatic Aberration
// aka: 
// RGB Split
// RGB Shift
// Color Fringing
// Lens Distortion (Chromatic)
// Prismatic Effect

void mainImage(out vec4 fragColor, in vec2 fragCoord ){
    vec2 uv = fragCoord.xy / iResolution.xy;
    vec2 center = vec2(0.5, 0.5);
    vec2 toCenter = uv - center;
    float dist = length(toCenter)  ;
    
    // Chromatic aberration amount
    float phase = mod(iTime, 6.28318530718);  // 2π
    float aberrationAmount = sin(phase) * 0.3 + 0.02;
    
    // Calculate offsets for each color channel
    vec2 redOffset = toCenter * aberrationAmount * dist;
    vec2 greenOffset = toCenter * (aberrationAmount * 0.5) * dist;
    vec2 blueOffset = toCenter * (aberrationAmount * 0.2) * dist;
    
    // Sample the texture for each color channel with respective offsets
    float r = texture(iChannel0, uv + redOffset).r;
    float g = texture(iChannel0, uv + greenOffset).g;
    float b = texture(iChannel0, uv + blueOffset).b;
    fragColor = vec4(r, g, b, 1.0);
}

void main(){
    mainImage(gl_FragColor, gl_FragCoord.xy);
}