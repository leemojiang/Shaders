# Shader入门

## 如何学习Shader？
几年前我就对Shader感兴趣，但始终觉得难以入门。最近重新学习时，却发现Shader其实很简单，颇有一种一通百通的感觉。总结下来，这次学习抛弃了从理论和概念入手的方式，而是直接从实践出发：第一步完全没有去学习Shader的语法，而是问自己“如何写一个最小的Shader程序，并让它跑起来？”然后以最快的速度找例子，或者用GPT把效果实现出来，再逐步迭代。

所以这份Shader学习笔记，我也准备以问题备忘录的形式来组织，也许这会是一种新的学习范式。

## 如何写一个最小的Shader程序，并让它跑起来？
### 有哪些最简单的Shader开发环境？
答案：**[ShaderToy](https://www.shadertoy.com/)** 可以直接在网站在线开发，也可以使用 VSCode 的 Shader 插件，体验非常丝滑。还有大量极好的例子可以参考，这比为了学习 Shader 先搭建一遍 OpenGL/WebGL 或者学习 Unity 省事多了。
### 一个最简单的Shader程序包含哪些部分？
- Shader 的 main 函数是什么？（在 ShaderToy 中是 `mainImage`）
- Shader 的输入输出是什么？

```glsl
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    // 将像素坐标归一化到 [0, 1] 范围
    vec2 uv = fragCoord.xy / iResolution.xy;
    // 输出颜色：UV 的 x、y 分量作为 R、G，固定 B=1, A=1
    fragColor = vec4(uv, 1.0, 1.0);
}
```
**输入**：像素的 2D 坐标（`fragCoord`）
**输出**：像素的 RGBA 颜色（`fragColor`）

### Shader 程序的特性是什么？
Shader 程序运行在 GPU 上，所有像素并行处理，就像每个像素都执行自己的 Shader 程序。因此 Shader 程序是**无状态的**（stateless），每个像素只能看到自己的坐标，无法直接访问其他像素的信息。这类似于多线程编程，每个线程（像素）都在自己的局部环境中独立处理。

### Shader 的更多语法细节
#### 如何让不同的像素之间共享同一信息？
**Uniform 变量**：Uniform 是全局常量，对所有像素都一样。用户的输入（如时间、鼠标位置、分辨率）也是通过这个机制传递的。

示例：使用时间（iTime）控制颜色动画
```glsl
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord.xy / iResolution.xy;

    // iTime 是 uniform 变量，表示运行时间（秒）
    float time = iTime;

    // 使用时间控制正弦波动画
    float r = sin(uv.x * 10.0 + time) * 0.5 + 0.5;
    float g = cos(uv.y * 8.0 + time * 1.5) * 0.5 + 0.5;
    float b = 0.5;

    fragColor = vec4(r, g, b, 1.0);
}
```

#### 如何输入外部资源，比如图片？
**纹理采样（Texture Sampling）**：通过 Channel 绑定机制，可以将外部图片作为纹理输入，在 Shader 中通过 UV 坐标进行采样。

示例：采样纹理并应用扭曲效果
```glsl
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord.xy / iResolution.xy;

    // 对 UV 坐标进行扭曲，产生波纹效果
    vec2 distortedUV = uv + vec2(
        sin(uv.y * 10.0 + iTime) * 0.05,
        cos(uv.x * 8.0 + iTime) * 0.05
    );

    // 从 iChannel0 采样纹理（需要在环境中绑定图片）
    vec4 texColor = texture(iChannel0, distortedUV);

    // 可以混合原始颜色和时间变化
    float pulse = sin(iTime) * 0.5 + 0.5;
    fragColor = mix(texColor, vec4(1.0, 0.5, 0.2, 1.0), pulse * 0.3);
}
```

#### 如何保留之前处理的信息？如何使用上一帧的信息？
**Buffer 机制**：Buffer 实际上也是一个在后台渲染的 Shader，可以把它理解为一个“隐形的显示屏”，通过实时计算更新其中的数据。Buffer 可以像图片一样被绑定，并通过 UV 坐标进行采样，从而实现帧间数据传递。

##### 在 ShaderToy 中使用 Buffer
ShaderToy 提供了四个 Buffer（A、B、C、D），每个都可以编写独立的 Shader。Buffer A 的输出可以作为纹理在 Main Image 或其他 Buffer 中采样。

示例：简单的数据累积效果（在 Buffer A 中）
```glsl
// Buffer A 的 Shader
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord.xy / iResolution.xy;

    // 采样上一帧的结果（Buffer A 自身）
    vec4 lastFrame = texture(iChannel0, uv);

    // 添加新的像素（鼠标位置处绘制亮点）
    vec2 mouseUV = iMouse.xy / iResolution.xy;
    float dist = distance(uv, mouseUV);
    float newDot = smoothstep(0.02, 0.01, dist);

    // 混合新旧数据（衰减旧数据，添加新数据）
    fragColor = lastFrame * 0.95 + vec4(1.0, 0.2, 0.1, 1.0) * newDot;
}
```

##### 在 VSCode 中使用 Buffer
**多文件方式**：创建多个 `.glsl` 文件，例如：
   - `bufferA.glsl` - 第一个 Buffer
   - `bufferB.glsl` - 第二个 Buffer
   - `main.glsl` - 主显示 Shader

**关键点**：无论使用哪种环境，Buffer 的核心思想是**将计算结果保存为纹理**，下一帧再作为输入使用，从而实现复杂的效果累积、物理模拟等。

## 小结
有了这些基础概念（程序的基本结构、运行环境、输入输出处理），一个最简单的 Shader 程序就已经可以完成了。接下来就可以开始实践，逐步探索更复杂的效果。

事实上这几个问题对其他编程问题也是一个极佳的学习框架:
- 程序使用什么开发环境? 如何组织项目代码?
- 程序的基本结构是什么?
    - 程序的main函数/入口点是什么?
    - 程序是如何被调用的? (Caller Callee 它和整体框架的调用是什么)

- 程序的数据逻辑/数据是如何在程序中流动的,从哪里到哪里?
    - 程序的输入输出是什么?
    - 程序在整个框架中数据的处理逻辑/流程是什么? 

- 程序的资源逻辑?
    - 程序如何使用外部资源?
    - 程序如何与用户互动?

- 程序内部的运行逻辑?
    - 程序如何与程序交互,比如跨线程共享数据?
    - 程序如何缓存之前的数据?

    

