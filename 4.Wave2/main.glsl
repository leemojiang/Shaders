#iChannel0 "file://./BufferA.glsl"
#iChannel1 "file://./BufferB.glsl"


void mainImage(out vec4 fragColor, in vec2 fragCoord){
    vec2 uv = fragCoord / iResolution.xy;

    float h = texture(iChannel0, uv).r;  // 波高（可能为负）

    // 映射：负值 → 蓝色，正值 → 红色
    vec3 col;
    if (h > 0.0) {
        col = vec3(h, 0.0, 0.0);   // 正值：红色
    } else {
        col = vec3(0.0, 0.0, -h);  // 负值：蓝色
    }

    fragColor = vec4(col *2.0, 1.0);


}

void main(){
    mainImage(gl_FragColor, gl_FragCoord.xy);
}
