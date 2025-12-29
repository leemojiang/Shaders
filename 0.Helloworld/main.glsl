#iChannel0 "file://./0.jpg"
#iChannel1 "file://./bufferA.glsl"

void mainImage(out vec4 fragColor ,  in vec2 fragCoord){
    vec2 uv = fragCoord.xy / iResolution.xy;
    vec4 color = texture(iChannel1, uv);
    vec4 color2 = texture(iChannel0, uv);
    // fragColor = vec4(color.rgb,1)+ color2;
    fragColor = color;
}

void main() {
    mainImage(gl_FragColor, gl_FragCoord.xy);
}
