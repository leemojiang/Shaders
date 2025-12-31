
// 网格步长 (纹理尺寸的倒数)
#iUniform float uTexelSize = 1 in {0.0,1.0} // vec2(1.0/width, 1.0/height)

// 波速 c, 时间步 dt, 单元长度 h
#iUniform float uWaveSpeed = 1.0 in {0.0,100.0}  // c
#iUniform float uDeltaTime = 0.001 in {0.0,1.0}  // Δt
#iUniform float uGridSpacing = 1 in {0.0,10} // h

// 阻尼系数 γ
#iUniform float uDamping = 0.03 in {0.0,2.0}    // 通常较小, 如 0.02