# GPT Image 与 Seedream 异步生图

使用 [quickstart.md](quickstart.md) 的 `ASYNC_BASE`：

```text
POST /v1/images/generations
```

模型 ID、尺寸与质量见 [生图模型与参数](image-models.md)。

## GPT Image

```json
{
  "model": "gpt-image-2-oai",
  "prompt": "创建图片,生成白底商品海报，保留参考主体与材质。",
  "image": ["https://example.com/reference.png"],
  "response_format": "url",
  "size": "2048x1152",
  "quality": "medium"
}
```

有参考图时传 `image` URL 数组，单张也使用数组。文生图省略 `image`。普通 G2.6 请求省略 `quality`。

生成透明 PNG 时，传 `background: "transparent"` 和 `output_format: "png"`。以下用 Sunburst 的 `xhigh` 档生成透明背景商品图。

```json
{
  "model": "gpt-image-2.6-sunburst-max-oai",
  "prompt": "创建图片,生成一张透明背景的咖啡杯商品图。",
  "response_format": "url",
  "size": "2048x2048",
  "quality": "xhigh",
  "background": "transparent",
  "output_format": "png"
}
```

## Seedream 5.0

```json
{
  "model": "doubao-seedream-5-0",
  "prompt": "生成竖版产品海报，背景简洁,9:16",
  "response_format": "url",
  "n": 1,
  "size": "2k",
  "watermark": false,
  "image": ["https://example.com/reference.png"]
}
```

`size` 为小写 `2k` 或 `4k`。Seedream 5.0 省略 `aspect_ratio`。

## Seedream 5 Pro 与 5.5

```json
{
  "model": "seedream-5-pro",
  "prompt": "生成竖版产品海报,9:16",
  "response_format": "url",
  "n": 1,
  "size": "2K",
  "aspect_ratio": "9:16",
  "watermark": false,
  "image": ["https://example.com/reference.png"]
}
```

Seedream 5 Pro 的 `size` 为大写 `1K` 或 `2K`。Seedream 5.5 复用上例的字段，`model` 改为 `seedream-5.5`，`size` 固定为 `2K`。

Seedream 请求使用非空提示词、`response_format: "url"`、`n: 1` 和 `watermark: false`，省略 `quality`。参考图使用公网 URL 数组，文生图省略 `image`。

## 结果

提交后保存任务 ID，按 [async-tasks.md](async-tasks.md) 查询。成功结果为 `result.data` 数组，图片地址位于 `result.data[*].url`；批量响应中位于 `items[*].result.data[*].url`。
