---
name: xinbao-api
description: 调用心宝 Xinbao API 的接入参考，涵盖模型选择、多模态聊天、异步生图、Seedream 5.5 Office 自定义尺寸、高清放大、视频生成、Seed Audio 配音与作曲、ComfyUI 和 PSD 分层。
---

# Xinbao API

为其他项目提供可直接使用的 API 请求与结果解析。

1. 阅读 [quickstart.md](references/quickstart.md)，确定 Base URL、鉴权和端点。
2. 从 [模型索引](references/models.json) 按接口查找 `models` 中的请求 ID。按下表读取对应的字段与示例。
3. 聊天请求解析响应；生成任务保存任务 ID，查询到终态并提取结果 URL。收到任务 ID 或 `202` 只表示提交成功。

| 能力 | 参考 |
| --- | --- |
| 聊天、图片理解、视频理解 | [multimodal-chat.md](references/multimodal-chat.md) |
| 生图模型、质量、尺寸、Seedream 5.5 选型与积分 | [image-models.md](references/image-models.md) |
| Gemini 异步生图与高清放大 | [async-image-tasks.md](references/async-image-tasks.md) |
| GPT Image、Seedream 请求 | [async-openai-image-tasks.md](references/async-openai-image-tasks.md) |
| 生图任务提交响应、查询与结果 | [async-tasks.md](references/async-tasks.md) |
| 视频模型、请求与查询 | [video-generation.md](references/video-generation.md) |
| HappyWan 请求与素材限制 | [video-doubao.md](references/video-doubao.md#happywan) |
| Seed Audio 1.5 配音、音效、作曲与音轨解析 | [五种音频模式](references/video-doubao.md#视频配音) |
| 图片工具、深度视频、PSD 分层 | [comfyui.md](references/comfyui.md) |

## Seedream 5.5 怎么选

- 常规 2K 选 `seedream-5.5`，三款中最便宜。
- 固定比例需要 3K 时选 `seedream-5.5-office`。支持 1K、2K、3K，传档位和 `aspect_ratio`。
- 自由比例或指定宽高选 `seedream-5.5-office-size`，无 3K 档。校验[像素范围](references/image-models.md#seedream-55-office)后传 `size: "宽x高"`，省略 `aspect_ratio`。

生图统一走异步接口。三款 Seedream 5.5 都无需在 `prompt` 末尾追加比例。普通版和 Office 用 `aspect_ratio` 指定比例，Office Size 用 `size` 指定宽高。参见[请求示例](references/async-openai-image-tasks.md#seedream-55)。

运行 `bash scripts/xinbao_curl_examples.sh --help` 查看 curl 模板。密钥取自本地环境变量 `XINBAO_API_KEY`。示例中的 `example.com` 是素材占位地址，调用前替换为真实公网 URL。
