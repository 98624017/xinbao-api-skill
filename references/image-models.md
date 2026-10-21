# 生图模型与参数

Gemini 请求见 [async-image-tasks.md](async-image-tasks.md)，GPT Image／Seedream 请求见 [async-openai-image-tasks.md](async-openai-image-tasks.md)。以下均为 API 的 `model` 值。

## 模型与输出参数

| 模型 ID | 输出参数 |
| --- | --- |
| `gemini-3.1-flash-lite-image` | Gemini `imageConfig` |
| `gemini-3.1-flash-image-preview` | Gemini `imageConfig` |
| `gemini-nano-banana-2.1` | Gemini `imageConfig` |
| `gemini-3-pro-image-preview` | Gemini `imageConfig` |
| `gemini-3-pro-image-preview-vip` | Gemini `imageConfig` |
| `gemini-3-pro-image-preview-svip` | Gemini `imageConfig` |
| `gpt-image-2.5-flare` | `size`，省略 `quality` |
| `gpt-image-2-oai` | `size`，`quality: low / medium / high` |
| `gpt-image-2.5-sunburst-oai` | `size`，`quality: low / medium / high` |
| `gpt-image-2.5-sunburst-max-oai` | `size`，`quality: xhigh / max` |
| `doubao-seedream-5-0` | `size: 2k / 4k`，小写 |
| `seedream-5-pro` | `size: 1K / 2K`，大写；`aspect_ratio` |

各模型均可使用文本或参考图生成图片。模型可用性以当前账号的 API 响应为准。

## Gemini

`generationConfig.imageConfig`：

- `output: "url"`。
- `imageSize: "1K" / "2K" / "4K"`。
- `aspectRatio`：`21:9`、`16:9`、`3:2`、`4:3`、`5:4`、`1:1`、`4:5`、`3:4`、`2:3`、`9:16`。

## GPT Image

`size` 使用 `宽x高` 字符串；`quality` 仅按上表对应模型传入。需要 Sunburst 的 `xhigh` 或 `max` 时，直接提交 `gpt-image-2.5-sunburst-max-oai`。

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

## Seedream

`doubao-seedream-5-0` 通过提示词描述目标比例，`size` 传 `2k` 或 `4k`。

`seedream-5-pro` 的 `aspect_ratio`：`9:21`、`9:16`、`2:3`、`3:4`、`1:1`、`4:3`、`3:2`、`16:9`、`21:9`；`size` 传 `1K` 或 `2K`。

两款均使用 `response_format: "url"`、`n: 1`、`watermark: false`，省略 `quality`。
