# GPT Image、Seedream、Midjourney 与 Muse 异步生图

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

普通版的 `size` 固定为大写 `2K`。用 `aspect_ratio` 指定比例，`prompt` 填画面描述或编辑指令。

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

Office 和 Office Size 的 `prompt` 只写画面描述或编辑指令。两种请求均省略 `resolution` 和 `ratio`。[Office 参数](image-models.md#seedream-55-office)

### 固定比例

`size` 可选 `1.5K`、`2K` 或 `3K`，`aspect_ratio` 传比例。旧请求中的 `1K` 改传 `1.5K`。下面用参考图生成横版海报。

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

`seedream-5.5-office-size` 用 `size` 指定像素宽高，以小写 `x` 分隔。请求省略 `aspect_ratio`。尺寸须同时满足三项限制，均包含边界值。

| 校验项 | 支持范围 |
| --- | --- |
| 宽和高 | 各为 1 至 8192 的整数 |
| 总像素（宽 × 高） | 921,600 至 8,294,400 |
| 宽高比 | `1:16` 至 `16:1` |

`1280x720` 达到总像素下限，`2880x2880` 和 `3840x2160` 达到上限。`512x8192` 和 `8192x512` 达到宽高比边界。`3072x3072` 超出总像素上限。需要 3K 方图时，选 Office 的 `3K` 和 `1:1` 预设。

以下请求使用 `750x8000` 生成商品详情长图。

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

## Midjourney

`mj_fast_imagine` 的参考价为 30 积分/次。一次请求可返回多张候选图。

`size` 填两个正整数构成的宽高比，如 `3:2` 或 `85:110`。`quality` 决定清晰度和比例范围，边界值均有效。

| 清晰度 | `quality` | 宽高比 |
| --- | --- | --- |
| 标准 | `sd` | `1:14` 至 `14:1` |
| 高清 | `hd` | `1:4` 至 `4:1` |

用 `style` 指定版本，例如 `style: "8.1"`。也可省略 `style`，在画面描述后用 `--v` 或 `--niji` 指定版本，如 `海边灯塔 --s 150 --v 8.1`。同时指定时，`style` 优先。

文生图省略 `image`。有参考图时，`image` 按顺序传最多 10 个公网 HTTP(S) 图片直链，单张不超过 20 MiB，支持 JPEG、PNG 和 WebP。省略 `n`、`aspect_ratio`、`stream`、`watermark` 和 `base64Array`。

```json
{
  "model": "mj_fast_imagine",
  "prompt": "海边灯塔，晨雾中的暖色灯光 --s 150",
  "style": "8.1",
  "quality": "sd",
  "size": "3:2",
  "response_format": "url"
}
```

任务成功后按顺序读取 `result.data[*].url`，保留[全部图片结果](async-tasks.md#图片结果)。

## Muse image 2.0

`muse-image-2.0` 用于生成静态图，参考价为 9 积分/张。生成视频请用 [Muse video 2.0](video-doubao.md#muse-video-20)。

`size` 可选 `1K`、`2K`、`4K`，`aspect_ratio` 可选 `1:1`、`3:4`、`4:3`、`9:16`、`16:9`、`21:9`。

`prompt` 填非空描述或编辑指令。文生图省略 `image`，有参考图时按原顺序传最多 6 个公网 HTTP(S) URL。省略 `quality`、`n`、`watermark`。需要透明背景时可用 [GPT Image](#gpt-image)。

```json
{
  "model": "muse-image-2.0",
  "prompt": "保留咖啡杯的形状，换成浅色木桌背景。",
  "size": "4K",
  "aspect_ratio": "9:16",
  "image": ["https://example.com/cup.png"],
  "response_format": "url"
}
```

## 结果

提交后保存任务 ID，按 [async-tasks.md](async-tasks.md) 查询。成功结果为 `result.data` 数组，图片地址位于 `result.data[*].url`；批量响应中位于 `items[*].result.data[*].url`。
