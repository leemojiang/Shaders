# Shader入门

## 如何学习Shader?
几年前我一直对Shader感兴趣,但是始终有点难以入门.结果最近回过头来看,却发现Shader如此简单,颇有一通百通的感觉.总结一下是这次学习抛弃了理论和概念的学习,直接从实践出发,比如我第一步完全没有去学习shader的语法,而是问自己我如何写一个最小的shader程序,然后让他跑起来? 然后以最快的速度找例子,或者问gpt把效果实现出来,然后进行迭代.

所以这份shader的学习笔记,我也准备以问题备忘录的形式进行组织,也许这将会是一种新型的学习范式.

## 如何写一个最小的shader程序,并让他跑起来?
### 有哪个最简单的Shader环境,可以让我开发Shader程序?
答案: ShaderToy 直接网站在线开发,也可以使用vscode的shader插件,体验非常丝滑.还有大量极好的例子可以参考,这可比为了学习shader先搭建一遍OpenGL/WebGL 或者学习Unity省事多了.
### 一个最简单的Shader程序包含哪些部分? 
- Shader的Main函数是什么? 
- Shader的输入输出是什么?

```
void mainImage(out vec4 fragColor ,  in vec2 fragCoord){
    vec2 uv = fragCoord.xy / iResolution.xy;
    fragColor = vec4(uv,1,1)
}
```
输入是pixel的坐标2D,输出是pixel的颜色 rgba

### Shader程序的特性是什么?
Shader程序运行在GPU上,所有像素并行处理,就像是每个像素都执行自己的Shader程序,所以Shader程序也是无记忆性的.每个Pixel只能看到自己的坐标,就像是多线程一样,每个像素都在自己的局部并行处理.

### Shader的更多语法细节:
- Shader如何让不同的Pixel之间共享同一信息?

    Uniform,用户的输入也是靠这个机制完成的.

- Shader如何输入外部资源,比如图片?
    
    Channel 绑定机制.

- Shader如何保留之前处理的信息?如果我想使用上一帧的信息?

    Buffer机制,其实Buffer也是一个在进行渲染的Shader,Buffer也可以绑定一个Shader,相当于一个没有被显示出来的显示屏,通过实施计算更新里面的数据.Buffer可以像是图片一样被绑定,并通过UV坐标进行Sample.

