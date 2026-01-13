// @shadertoy buffer FORMAT=rgba32f FILTER=nearest WRAP=clamp

#iChannel0 "file://./BufferA.glsl"
#iChannel0::MinFilter "Linear"
#iChannel0::MagFilter "Linear"
#iChannel0::WrapMode "Clamp"


void mainImage(out vec4 fragColor, in vec2 fragCoord){
    fragColor = texture(iChannel0, fragCoord/iResolution.xy);
}

void main(){
    mainImage(gl_FragColor, gl_FragCoord.xy);
}