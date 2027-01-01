# Baby1948 in the browser

[Baby1948](https://github.com/kotselidis/baby1948) shows the Manchester Baby of 1948, the first computer that ran a program from its own memory, and then a million of them. 643,280 of them can also tell a story: together they calculate a small language model. This version runs in the browser alone: the TornadoVM kernels run on your graphics card through WebGPU, and the rest of the Java runs as JavaScript.

**Open it: https://kotselidis.net/baby1948-web/**

You need a browser with WebGPU, such as a current Chrome.

## What is different

- The narrator reads the tutorial, the explanation of the story and the first story with the voice of the original, which was recorded. What he says about a running program changes each time, and so do the other stories, so there he speaks with a voice of your own computer. If it has no English voice, you can read what he says.
- "Find a program" compares the GPU with one core of the CPU and plain Java. The original also uses all cores, and the Vector API.
- The page does not say how busy the GPU and the CPU are, because a browser does not tell.

## Build it

With JDK 25:

```bash
./mvnw package
```

The site is then in `target/site`. Serve it from localhost or with `https`. TornadoVM is needed only if a kernel changes. The project was converted with [demo-to-go](https://github.com/kotselidis/demo-to-go).

## The story

The model is [stories260K](https://huggingface.co/karpathy/tinyllamas) by Andrej Karpathy, under the MIT licence. [Baby1948](https://github.com/kotselidis/baby1948) explains how the machines calculate it.

## Photos

The photos show the replica in the Science and Industry Museum in Manchester, made darker: the round screen is [SSEM Manchester museum close up](https://commons.wikimedia.org/wiki/File:SSEM_Manchester_museum_close_up.jpg) by Parrot of Doom, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/), and all of it is [Manchester baby head on](https://commons.wikimedia.org/wiki/File:Manchester_baby_head_on.JPG) by Geni, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), made smaller.
