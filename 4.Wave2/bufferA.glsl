
#iChannel0 "self" 
#iChannel1 "file://./BufferB.glsl"
#include "common.glsl"

#iChannel0::MinFilter "Linear"
#iChannel0::MagFilter "Linear"
#iChannel0::WrapMode "Clamp"
#iChannel1::MinFilter "Linear"
#iChannel1::MagFilter "Linear"
#iChannel1::WrapMode "Clamp"



void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;

    // 初始化（前两帧） 
    // if (iFrame < 2) { 
    //     float d = length(uv - 0.5); 
    //     float h =  exp(-d * 30.0); // 初始脉冲 
    //     fragColor = vec4(h, 0.0, 0.0, 1.0); 
    //     return;
    // }
    if(iFrame == 0) {
        float d = length(uv - 0.5);
        float h = exp(-d * 40.0);
        fragColor = vec4(h, 0, 0, 1);
        return;
    }

    if(iFrame == 1) {
        float d = length(uv - 0.5);
        float h = exp(-d * 40.0) * 0.97;  // 初始速度
        fragColor = vec4(h, 0, 0, 1);
        return;
    }

    // 读取当前高度和速度
    float u_curr = texture(iChannel0, uv).r; //u^n
    float u_prev = texture(iChannel1, uv).r; //u^(n-1)

    bool clicked = (iMouse.z > 0.0) && (iMouse.w > 0.0);
    // 鼠标按下注入扰动
    if(clicked) {
        vec2 m = iMouse.xy / iResolution.xy;
        float d = length(uv - m);

    // 鼠标按住时的连续脉冲
        float amp = 0.3;        // 连续注入必须非常小
        float sigma = 0.01;     // 半径
        float pulse = amp * exp(-d * d / (2.0 * sigma * sigma));

    // 给当前高度加扰动
        u_curr += pulse;

    // 给上一帧加一个稍弱的扰动（制造速度）
        u_prev += pulse * 0.80;
    }

    // 采样邻域 
    float uL = texture(iChannel0, uv + vec2(-1, 0) * uTexelSize).r;  // u_{i-1,j}^n
    float uR = texture(iChannel0, uv + vec2(1, 0) * uTexelSize).r;  // u_{i+1,j}^n
    float uU = texture(iChannel0, uv + vec2(0, 1) * uTexelSize).r;  // u_{i,j-1}^n
    float uD = texture(iChannel0, uv + vec2(0, -1) * uTexelSize).r;  // u_{i,j+1}^n

    //
    // 边界反射
    if(uv.x <= uTexelSize) {
        uL = u_curr;  // 左边界：左邻居 = 自己
    }
    if(uv.x >= 1.0 - uTexelSize) {
        uR = u_curr;  // 右边界
    }
    if(uv.y <= uTexelSize) {
        uD = u_curr;  // 下边界
    }
    if(uv.y >= 1.0 - uTexelSize) {
        uU = u_curr;  // 上边界
    }

    // 拉普拉斯 ∇^2 u
    float laplacian = (uL + uR + uD + uU - 4.0 * u_curr) / (uGridSpacing * uGridSpacing);

    // λ^2 = (c Δt / h)^2
    float lambda2 = (uWaveSpeed * uDeltaTime / uGridSpacing);
    lambda2 = lambda2 * lambda2;

    // 阻尼离散里使用 γ Δt
    float damp = uDamping * uDeltaTime;

    // 根据推导:
    // u^{n+1} = (2 - γΔt) u^n - (1 - γΔt) u^{n-1} + λ^2 * h^2 * ∇^2u
    // 注意 laplacian 里已经除过 h^2, 所以这里不用再乘 h^2
    float u_next = (2.0 - damp) * u_curr - (1.0 - damp) * u_prev + lambda2 * laplacian;

    fragColor = vec4(u_next, 0.0, 0.0, 1.0);
}

void main() {
    mainImage(gl_FragColor, gl_FragCoord.xy);
}