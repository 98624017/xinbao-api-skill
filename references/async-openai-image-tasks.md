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

## Seedream 通用字段

常规 2K 选最便宜的 `seedream-5.5`。固定比例需要 3K 选 `seedream-5.5-office`。自由比例选 `seedream-5.5-office-size`，无 3K 档。详见[三款 5.5 的参数和参考积分](image-models.md#seedream-55-怎么选)。

每次生成一张。传非空 `prompt`、`response_format: "url"`、`n: 1` 和 `watermark: false`，省略 `quality`。参考图用 `image` 数组，最多 6 个公网 HTTP(S) URL。单张也用数组，文生图省略 `image`。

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

`size` 为小写 `2k` 或 `4k`。在提示词末尾追加英文逗号和比例，省略 `aspect_ratio`。

## Seedream 5.5

Seedream 5.5 系列的 `prompt` 只写画面描述或编辑指令，无需追加比例。普通版的 `size` 固定为大写 `2K`，用 `aspect_ratio` 指定比例。

```json
{
  "model": "seedream-5.5",
  "prompt": "生成产品海报，保留包装细节，背景简洁。",
  "response_format": "url",
  "n": 1,
  "size": "2K",
  "aspect_ratio": "9:16",
  "watermark": false,
  "image": ["https://example.com/reference.png"]
}
```

## Seedream 5.5 Office

按[预设与自定义尺寸规则](image-models.md#seedream-55-office)选择请求。两种写法都省略 `resolution` 和 `ratio`。

### 固定比例

选 `1K`、`2K` 或 `3K` 时，`size` 传档位，`aspect_ratio` 传比例。下面用参考图生成横版海报。

```json
{
  "model": "seedream-5.5-office",
  "prompt": "保留咖啡杯的釉色与纹理，生成横版海报。",
  "response_format": "url",
  "n": 1,
  "size": "3K",
  "aspect_ratio": "16:9",
  "watermark": false,
  "image": ["https://example.com/product.png"]
}
```

### 自定义尺寸

`seedream-5.5-office-size` 只接受像素尺寸，省略 `aspect_ratio`。以下请求生成一张宽 750 像素、高 8000 像素的长图。

```json
{
  "model": "seedream-5.5-office-size",
  "prompt": "生成咖啡杯商品详情长图，从上到下展示外观、釉色与杯底细节。",
  "response_format": "url",
  "n": 1,
  "size": "750x8000",
  "watermark": false
}
```

## 结果

提交后保存任务 ID，按 [async-tasks.md](async-tasks.md) 查询。成功结果为 `result.data` 数组，图片地址位于 `result.data[*].url`；批量响应中位于 `items[*].result.data[*].url`。
