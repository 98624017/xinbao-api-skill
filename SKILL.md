---
name: xinbao-api
description: 调用心宝 Xinbao API 的接入参考，涵盖模型与参数、多模态聊天、异步生图、视频生成、ComfyUI 和 PSD 分层。
---

# Xinbao API

为其他项目提供可直接使用的 API 请求与结果解析。

1. 阅读 [quickstart.md](references/quickstart.md)，确定 Base URL、鉴权和端点。
2. 按下表读取所需能力，使用实际 API 模型 ID 和对应字段构造请求。
3. 聊天请求解析响应；生成任务保存任务 ID，查询到终态并提取结果 URL。收到任务 ID 或 `202` 只表示提交成功。

| 能力 | 参考 |
| --- | --- |
| 聊天、图片理解、视频理解 | [multimodal-chat.md](references/multimodal-chat.md) |
| 生图模型、质量、尺寸 | [image-models.md](references/image-models.md) |
| Gemini 异步生图请求 | [async-image-tasks.md](references/async-image-tasks.md) |
| GPT Image、Seedream 请求 | [async-openai-image-tasks.md](references/async-openai-image-tasks.md) |
| 生图任务提交响应、查询与结果 | [async-tasks.md](references/async-tasks.md) |
| 视频模型、请求与查询 | [video-generation.md](references/video-generation.md) |
| 图片工具、深度视频、PSD 分层 | [comfyui.md](references/comfyui.md) |

生图统一走异步接口，按“模型参数 → 对应请求体 → 共用任务流”读取。示例中的 `example.com` 是素材占位地址，调用前替换为真实公网 URL。

curl 模板：`bash scripts/xinbao_curl_examples.sh --help`。请求使用本地环境变量 `XINBAO_API_KEY`。
