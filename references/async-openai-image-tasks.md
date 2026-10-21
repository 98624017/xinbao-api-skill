# GPT Image 与 Seedream 异步生图

使用 [quickstart.md](quickstart.md) 的 `ASYNC_BASE`：

```text
POST /v1/images/generations
```

模型、尺寸与质量见 [image-models.md](image-models.md)。三种请求体如下。

## GPT Image

```json
{
  "model": "gpt-image-2-oai",
  "prompt": "生成白底商品海报，保留参考主体与材质。",
  "image": ["https://example.com/reference.png"],
  "response_format": "url",
  "size": "2048x1152",
  "quality": "medium"
}
```

有参考图时传 `image` URL 数组，单张也使用数组；文生图省略 `image`。Flare 省略 `quality`；Sunburst 使用 `xhigh` 或 `max` 时，`model` 传 `gpt-image-2.5-sunburst-max-oai`。

## Seedream 5.0

```json
{
  "model": "doubao-seedream-5-0",
  "prompt": "生成9:16竖版产品海报，背景简洁。",
  "response_format": "url",
  "n": 1,
  "size": "2k",
  "watermark": false,
  "image": ["https://example.com/reference.png"]
}
```

`size` 为小写 `2k` 或 `4k`，比例在提示词中描述；省略 `aspect_ratio` 与 `quality`。

## Seedream 5 Pro

```json
{
  "model": "seedream-5-pro",
  "prompt": "生成超长竖版产品海报。",
  "response_format": "url",
  "n": 1,
  "size": "2K",
  "aspect_ratio": "9:21",
  "watermark": false,
  "image": ["https://example.com/reference.png"]
}
```

`size` 为大写 `1K` 或 `2K`，通过 `aspect_ratio` 指定比例，省略 `quality`。Seedream 两款均使用非空提示词，参考图使用公网 URL 数组；文生图省略 `image`。

## 结果

提交后保存任务 ID，按 [async-tasks.md](async-tasks.md) 查询。成功结果为 `result.data` 数组，图片地址位于 `result.data[*].url`；批量响应中位于 `items[*].result.data[*].url`。
