#iChannel0 "file://./0.jpg"

void mainImage(out vec4 fragColor ,  in vec2 fragCoord){
    vec2 uv = fragCoord.xy / iResolution.xy;
    vec4 color = texture(iChannel0,uv);
    fragColor = color;
}

void main() {
    mainImage(gl_FragColor, gl_FragCoord.xy);
}
