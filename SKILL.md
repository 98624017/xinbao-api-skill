---
name: xinbao-api
description: 调用心宝 Xinbao API 的接入参考，涵盖多模态聊天、异步生图（Gemini、GPT Image、Seedream 5.5 Office 自定义尺寸、Midjourney、Muse）、高清放大、视频生成（全能视频 SD、SD 特价、Wan、可灵、Muse、Magi-2.5）、Seed Audio 配音与作曲、ComfyUI 和 PSD 分层。
---

# Xinbao API

为其他项目提供可直接使用的 API 请求与结果解析。

1. 阅读 [quickstart.md](references/quickstart.md)，确定 Base URL、鉴权和端点。
2. 新请求从 `models` 选用现行 ID。`legacy: true` 标记兼容项。已有集成应尽快按迁移说明切换，已受理任务按原任务 ID 查询。[模型索引](references/models.json)
3. 聊天请求解析响应；生成任务保存任务 ID，查询到终态并提取结果 URL。收到任务 ID 或 `202` 只表示提交成功。

| 能力 | 参考 |
| --- | --- |
| 聊天、图片理解、视频理解 | [multimodal-chat.md](references/multimodal-chat.md) |
| 生图模型、质量、尺寸与 Seedream 5.5 选型 | [image-models.md](references/image-models.md) |
| Gemini 异步生图与高清放大 | [async-image-tasks.md](references/async-image-tasks.md) |
| GPT Image、Seedream 请求 | [async-openai-image-tasks.md](references/async-openai-image-tasks.md) |
| Midjourney（MJ）版本、比例与多图结果 | [Midjourney](references/async-openai-image-tasks.md#midjourney) |
| Muse 2.0 生图或视频 | [生图](references/async-openai-image-tasks.md#muse-image-20) · [视频](references/video-doubao.md#muse-video-20) |
| 生图任务提交响应、查询与结果 | [async-tasks.md](references/async-tasks.md) |
| 视频选型与任务查询 | [视频模型表](references/video-generation.md#模型与输入) |
| 可灵 4.5 多图参考与旧模型迁移 | [现行请求](references/video-doubao.md#可灵-45-预览) · [旧 ID](references/video-generation.md#旧模型迁移) |
| Magi-2.5 视频生成 | [请求示例与参考素材限制](references/video-doubao.md#magi-25) |
| 视频请求、参考素材限制与示例 | [视频请求字段](references/video-doubao.md#unified) |
| 旧 S2、全能图片2 lite 迁移 | [旧 S2](references/video-generation.md#旧-s2-迁移) · [全能图片2 lite](references/image-models.md#全能图片2-lite-迁移) |
| Seed Audio 1.5 配音、音效、作曲与音轨解析 | [五种音频模式](references/video-doubao.md#视频配音) |
| 图片工具、深度视频、PSD 分层 | [comfyui.md](references/comfyui.md) |

提交视频任务时，按模型表配对 `model` 和 `resolution`。例如 MiniMax H3V 的 `tyh3-minimaxh3v-2k` 要传 `resolution: "1080p"`。

## Seedream 5.5 怎么选

- 常规 2K 选 `seedream-5.5`。
- 固定比例需要 1.5K 或 3K 时选 `seedream-5.5-office`。支持 1.5K、2K、3K，传档位和 `aspect_ratio`。
- 自由比例或指定宽高选 `seedream-5.5-office-size`，无 3K 档。传 `size: "宽x高"`，省略 `aspect_ratio`。见 [Office Size 支持范围](references/async-openai-image-tasks.md#自定义尺寸)。

生图统一走异步接口。普通版和 Office 用 `aspect_ratio` 指定比例，Office Size 用 `size` 指定宽高。按所选模型的示例组织提示词。[请求示例](references/async-openai-image-tasks.md#seedream-55)

运行 `bash scripts/xinbao_curl_examples.sh --help` 查看 curl 模板。密钥取自本地环境变量 `XINBAO_API_KEY`。示例中的 `example.com` 是素材占位地址，调用前替换为真实公网 URL。
