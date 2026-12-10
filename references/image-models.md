# 生图模型与参数

Gemini 请求见 [async-image-tasks.md](async-image-tasks.md)，GPT Image／Seedream 请求见 [async-openai-image-tasks.md](async-openai-image-tasks.md)。前端别名用于查找对应模型，请求中的 `model` 使用 API 模型 ID。

## 模型与输出参数

| 模型 ID | 前端别名 | 输出参数 |
| --- | --- | --- |
| `gemini-3.1-flash-lite-image` | 全能图片2 lite | Gemini `imageConfig` |
| `gemini-3.1-flash-image-preview` | 全能图片2 | Gemini `imageConfig` |
| `gemini-nano-banana-2.1` | 全能图片2.1 | Gemini `imageConfig` |
| `gemini-nano-banana-3` | 全能图片3 | Gemini `imageConfig`，另支持 `8K`、背景与思考强度 |
| `gemini-3-pro-image-preview` | 全能图片Pro | Gemini `imageConfig` |
| `gemini-3-pro-image-preview-vip` | 全能图片Pro Vip | Gemini `imageConfig` |
| `gemini-3-pro-image-preview-svip` | 全能图片Pro Svip | Gemini `imageConfig` |
| `gpt-image-2.6` | 全能图片G2.6 | `size`，省略 `quality` |
| `gpt-image-2-oai` | 全能图片G2 OAI | `size`，`quality: low / medium / high` |
| `gpt-image-2.6-sunburst-oai` | 全能图片G2.6 S OAI | `size`，`quality: low / medium / high` |
| `gpt-image-2.6-sunburst-max-oai` | 全能图片G2.6 S OAI | `size`，`quality: xhigh / max` |
| `doubao-seedream-5-0` | Seedream 5.0 | `size: 2k / 4k`，小写 |
| `seedream-5.5` | Seedream 5.5 | `size: 2K`，大写；`aspect_ratio` |

各模型均可使用文本或参考图生成图片。模型可用性以当前账号的 API 响应为准。

## Gemini

`generationConfig.imageConfig`：

- `output: "url"`。
- `imageSize: "1K" / "2K" / "4K"`。全能图片3 另支持 `"8K"`。
- `aspectRatio`：`21:9`、`16:9`、`3:2`、`4:3`、`5:4`、`1:1`、`4:5`、`3:4`、`2:3`、`9:16`。

## GPT Image

`size` 使用 `宽x高` 字符串。按上表用 `quality` 区分 Sunburst 的两条请求路由。GPT Image 静态图可输出透明 PNG。参考客户端已暂停新建 GIF。

常用 `size`：

| 比例 | 较小尺寸 | 中等尺寸 | 较大尺寸 |
| --- | --- | --- | --- |
| `1:1` | `1024x1024` | `2048x2048` | `2880x2880` |
| `3:2` | `1536x1024` | `2048x1360` | `3504x2336` |
| `2:3` | `1024x1536` | `1360x2048` | `2336x3504` |
| `4:3` | `1024x768` | `2048x1536` | `3264x2448` |
| `3:4` | `768x1024` | `1536x2048` | `2448x3264` |
| `16:9` | `1280x720` | `2048x1152` | `3840x2160` |
| `9:16` | `720x1280` | `1152x2048` | `2160x3840` |
| `21:9` | `1344x576` | `2400x1024` | `3840x1648` |

迁移旧请求时，把 `gpt-image-2`、`gpt-image-2.5-flare` 和 `gpt-image-2.5-flare-oai` 改为 `gpt-image-2.6`，并省略 `quality`。G2.5 Sunburst 的 `-oai` 和 `-max-oai` 分别对应表中的 G2.6 路由。

## Seedream

两款均使用 `9:16`、`2:3`、`3:4`、`1:1`、`4:3`、`3:2`、`16:9` 或 `21:9`。在 `prompt` 末尾追加英文逗号和比例。Seedream 5.5 同时传 `aspect_ratio`。
