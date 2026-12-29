# 生图模型与参数

Gemini 把模型 ID 写入[请求路径](async-image-tasks.md)。GPT Image、Seedream、Midjourney 和 Muse 把模型 ID 写入[请求体](async-openai-image-tasks.md)的 `model` 字段。

## 模型与输出参数

| 模型 ID | 模型名称 | 输出参数 |
| --- | --- | --- |
| `gemini-3.1-flash-image-preview` | 全能图片2 | Gemini `imageConfig` |
| `gemini-nano-banana-2.1` | 全能图片2.1 | Gemini `imageConfig` |
| `gemini-nano-banana-3` | 全能图片3 | 支持 `8K`、背景、思考强度和[高清放大](async-image-tasks.md#高清放大) |
| `gemini-nano-banana-3-vip` | 全能图片3Vip | 与全能图片3共用请求格式，使用独立模型 ID |
| `gemini-3-pro-image-preview` | 全能图片Pro | Gemini `imageConfig` |
| `gemini-3-pro-image-preview-vip` | 全能图片Pro Vip | Gemini `imageConfig` |
| `gemini-3-pro-image-preview-svip` | 全能图片Pro Svip | Gemini `imageConfig` |
| `gpt-image-2.6` | 全能图片G2.6 | `size`，省略 `quality` |
| `gpt-image-2-oai` | 全能图片G2 OAI | `size`，`quality: low / medium / high` |
| `gpt-image-2.6-sunburst-oai` | 全能图片G2.6 S OAI | `size`，`quality: low / medium / high` |
| `gpt-image-2.6-sunburst-max-oai` | 全能图片G2.6 S OAI | `size`，`quality: xhigh / max` |
| `doubao-seedream-5-0` | Seedream 5.0 | `size: 2k / 4k`，小写 |
| `seedream-5.5` | Seedream 5.5 | 三款中最便宜，固定比例，仅 `2K` |
| `seedream-5.5-office` | Seedream 5.5 Office | 固定比例，可选 `1.5K`、`2K`、`3K` |
| `seedream-5.5-office-size` | Seedream 5.5 Office Size | 自由比例，指定宽高，无 `3K` 档 |
| `mj_fast_imagine` | [Midjourney](async-openai-image-tasks.md#midjourney) | `size` 传比例，`quality` 传 `sd` 或 `hd`，可返回多张候选图 |
| `muse-image-2.0` | [Muse image 2.0](async-openai-image-tasks.md#muse-image-20) | `size` 传 `1K`、`2K` 或 `4K`，`aspect_ratio` 传固定比例 |

各模型均可使用文本或参考图生成图片。模型可用性以当前账号的 API 响应为准。

## Gemini

`generationConfig.imageConfig`：

- `output: "url"`。
- `imageSize` 可选 `1K`、`2K`、`4K`。全能图片3和全能图片3Vip 还支持 `8K`。
- `aspectRatio`：`21:9`、`16:9`、`3:2`、`4:3`、`5:4`、`1:1`、`4:5`、`3:4`、`2:3`、`9:16`。

### 全能图片2 lite 迁移

全能图片2 lite（`gemini-3.1-flash-lite-image`）转为兼容项，停止日常维护。已有集成应尽快改用全能图片2，在 `ASYNC_BASE` 提交 `POST /v1beta/models/gemini-3.1-flash-image-preview:generateContent`。按 Gemini 请求格式传参，已受理任务继续用原任务 ID 查询。[Gemini 请求格式](async-image-tasks.md#常规生图) · [任务查询](async-tasks.md#查询)

## GPT Image

`size` 使用 `宽x高` 字符串。按上表用 `quality` 区分 Sunburst 的两条请求路由。GPT Image 静态图可输出透明 PNG，本指南仅提供静态图示例。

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

### Seedream 5.5 怎么选

| 需求 | 请求 `model` | `size` | `aspect_ratio` | 参考积分/张 |
| --- | --- | --- | --- | ---: |
| 常规 2K，三款中最便宜 | [`seedream-5.5`](async-openai-image-tasks.md#seedream-55) | `2K` | 固定比例 | 12 |
| 需要 1.5K 或 3K 预设 | [`seedream-5.5-office`](async-openai-image-tasks.md#固定比例) | `1.5K`、`2K`、`3K` | 固定比例 | 1.5K、2K 为 14.4，3K 为 21 |
| 自由比例、长图或指定宽高 | [`seedream-5.5-office-size`](async-openai-image-tasks.md#自定义尺寸) | `宽x高`，无 `3K` 档 | 省略 | 14.4 |

普通版和 Office 用 `aspect_ratio` 指定比例，Office Size 用 `size` 指定宽高。[三款模型的提示词与请求示例](async-openai-image-tasks.md#seedream-55)

固定比例可选 `9:16`、`2:3`、`3:4`、`1:1`、`4:3`、`3:2`、`16:9`、`21:9`。不接受 `auto` 或 `9:21`。

### Seedream 5.5 Office

Office 和 Office Size 的提示词去掉首尾空白后限 1 至 5,000 个字符。最多使用 6 张公网参考图。

需要 `3K` 横图时，用 Office 传 `size: "3K"` 和 `aspect_ratio: "16:9"`。需要精确的 `3840x2160` 时，用 Office Size 传 `size: "3840x2160"`。

自定义尺寸统一按每张 14.4 积分估算。单边、总像素和宽高比限制见 [Office Size 支持范围](async-openai-image-tasks.md#自定义尺寸)。
