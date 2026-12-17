<!-- 由 python3 scripts/build_api_docs.py 生成。 -->

# 心宝 API 接入参考

版本 `v0.4.0` · `2026-12-17` · [Skill (skills.sh)](https://skills.sh/98624017/xinbao-api-skill/xinbao-api)

## 最近更新（Changelog）

### 新增

- [在线 API 文档](https://doc.xinbao-ai.com/) 随主分支更新，页首显示版本号、日期和 Skill 链接。
- Seedream 5.5 新增两款 Office。[普通版](#async-openai-image-tasks-seedream-55) 2K 最便宜，需要 3K 选 [Office](#async-openai-image-tasks-固定比例)，自由比例选 [Office Size](#async-openai-image-tasks-自定义尺寸)（无 3K 档）。[对比尺寸与积分](#image-models-seedream-55-怎么选)
- [全能图片3Vip](#async-image-tasks-常规生图) 与全能图片3共用生图和[高清放大](#async-image-tasks-高清放大)请求格式。
- HappyWan 新增[图音版](#video-doubao-happywan-图音版)和[按次特价版](#video-doubao-happywan-全参版与特价版)。
- [Seed Audio 1.5](#video-doubao-视频配音) 支持视频配音。

## 目录

- [接入入口](#quickstart)
- [多模态聊天](#multimodal-chat)
- [生图模型与参数](#image-models)
- [Gemini 异步生图](#async-image-tasks)
- [GPT Image 与 Seedream 异步生图](#async-openai-image-tasks)
- [异步生图任务流](#async-tasks)
- [视频 API](#video-generation)
- [视频请求体](#video-doubao)
- [ComfyUI 与 PSD API](#comfyui)

<a name="quickstart"></a>

## 接入入口

<a name="quickstart-鉴权与-base-url"></a>

### 鉴权与 Base URL

```http
Authorization: Bearer <API_KEY>
Content-Type: application/json
```

GET 请求只需鉴权头。

| 名称 | Base URL | 用途 |
| --- | --- | --- |
| `MAIN_BASE` | `https://api.xinbao-ai.com` | 聊天、视频生成与配音、图片工具、PSD 分层 |
| `ASYNC_BASE` | `https://async.xinbao-ai.com` | 异步生图与图片任务查询 |

<a name="quickstart-端点"></a>

### 端点

| 能力 | Base | 方法与路径 |
| --- | --- | --- |
| 多模态聊天 | `MAIN_BASE` | `POST /v1/chat/completions` |
| Gemini 异步生图 | `ASYNC_BASE` | `POST /v1beta/models/{model}:generateContent` |
| GPT Image、Seedream 异步生图 | `ASYNC_BASE` | `POST /v1/images/generations` |
| 生图单任务查询 | `ASYNC_BASE` | `GET /v1/tasks/{id}` |
| 生图批量查询 | `ASYNC_BASE` | `POST /v1/tasks/batch-get` |
| 生图首图跳转 | `ASYNC_BASE` | `GET /v1/tasks/{id}/content` |
| 视频生成与配音、图片工具、PSD 分层提交 | `MAIN_BASE` | `POST /v1/videos` |
| 视频生成与配音、图片工具、PSD 分层查询 | `MAIN_BASE` | `GET /v1/videos/{id}` |

异步生图与视频生成的参考素材使用公网 HTTP(S) URL，视频配音只用公网 HTTPS URL。提交响应中的相对 `polling_url`、`content_url` 按提交所用 Base URL 解析。`/v1/videos` 的结果类型由具体模型决定。

<a name="quickstart-用-curl-提交-json"></a>

### 用 curl 提交 JSON

将选定的 JSON 示例保存为 `request.json`。在当前 shell 中设置 `XINBAO_API_KEY`，再按上表将 `POST_URL` 设为 Base URL 与提交路径拼接后的完整地址。

```bash
curl -sS "$POST_URL" \
  -H "Authorization: Bearer $XINBAO_API_KEY" \
  -H 'Content-Type: application/json' \
  --data-binary @request.json
```

<a name="quickstart-错误处理"></a>

### 错误处理

| 响应 | 处理 |
| --- | --- |
| `400` | 读取错误详情，核对模型、字段类型、参数及素材 |
| `401/403` | 核对 Key、Bearer 格式与权限 |
| `404` / `invalid_model` | 核对模型 ID、端点及账号可用性 |
| `429` | 按 `Retry-After` 退避 |
| 生图 `/content` 返回 `409 task_not_ready` | 继续查询原任务 |
| 任务 `failed` | 读取 `error.code`、`error.message`，结束该任务轮询 |
| 提交后断连或任务 `uncertain` | 核对远端任务后再决定是否重新提交 |

已取得任务 ID 后通过查询恢复进度。等待超时不表示远端取消；创建请求结果不确定时，自动重发可能创建重复任务。

<a name="multimodal-chat"></a>

## 多模态聊天

使用 [接入入口](#quickstart) 的 `MAIN_BASE`：

```text
POST /v1/chat/completions
```

<a name="multimodal-chat-模型与字段"></a>

### 模型与字段

常用模型：`gemini-3-flash-c`、`gemini-3-pro-preview-c`；视频理解使用 `spft`。

| 字段 | 用法 |
| --- | --- |
| `model` | 精确模型 ID |
| `messages` | 消息数组，支持 `system`、`user` 等角色 |
| `messages[].content` | 文本或多模态 parts 数组 |
| `stream` | `true` 使用 SSE，`false` 返回完整 JSON |
| `max_tokens` | 输出 token 上限；`spft` 省略整个字段 |
| `temperature` | 按任务需要传入 |
| `response_format` | 需要结构化输出时传 `json_schema` 等模型支持的格式 |

<a name="multimodal-chat-图片理解"></a>

### 图片理解

```json
{
  "model": "gemini-3-flash-c",
  "stream": true,
  "messages": [
    {
      "role": "user",
      "content": [
        { "type": "text", "text": "描述这张商品图的结构与材质。" },
        { "type": "image_url", "image_url": { "url": "https://example.com/product.png" } }
      ]
    }
  ],
  "max_tokens": 1024
}
```

模型支持 data URL 时，`image_url.url` 也可使用完整的 `data:image/...;base64,...`。

<a name="multimodal-chat-spft-视频理解"></a>

### spft 视频理解

使用公网视频 URL，省略 `max_tokens`。如需参考图，在同一 `content` 数组中另加 `image_url` 项。

```json
{
  "model": "spft",
  "stream": true,
  "messages": [
    {
      "role": "user",
      "content": [
        { "type": "video_url", "video_url": { "url": "https://example.com/clip.mp4" } },
        { "type": "text", "text": "按镜头描述这段视频。" }
      ]
    }
  ]
}
```

<a name="multimodal-chat-结果解析"></a>

### 结果解析

- SSE：逐条解析 `data:` JSON，拼接 `choices[*].delta.content`，收到 `[DONE]` 后结束；中途断流应报告结果不完整。
- 完整 JSON：读取 `choices[0].message.content`。
- content 为字符串时直接使用；为数组时只拼接 `type: "text"` 的 `text`。
- 结构化输出再按目标 schema 校验。响应 `model` 可能是渠道映射后的 ID，与请求值不同。

<a name="image-models"></a>

## 生图模型与参数

Gemini 把模型 ID 写入[请求路径](#async-image-tasks)。GPT Image 和 Seedream 把模型 ID 写入[请求体](#async-openai-image-tasks)的 `model` 字段。

<a name="image-models-模型与输出参数"></a>

### 模型与输出参数

| 模型 ID | 显示名称 | 输出参数 |
| --- | --- | --- |
| `gemini-3.1-flash-lite-image` | 全能图片2 lite | Gemini `imageConfig` |
| `gemini-3.1-flash-image-preview` | 全能图片2 | Gemini `imageConfig` |
| `gemini-nano-banana-2.1` | 全能图片2.1 | Gemini `imageConfig` |
| `gemini-nano-banana-3` | 全能图片3 | 支持 `8K`、背景、思考强度和[高清放大](#async-image-tasks-高清放大) |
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
| `seedream-5.5-office` | Seedream 5.5 Office | 固定比例，可选 `1K`、`2K`、`3K` |
| `seedream-5.5-office-size` | Seedream 5.5 Office Size | 自由比例，指定宽高，无 `3K` 档 |

各模型均可使用文本或参考图生成图片。模型可用性以当前账号的 API 响应为准。

<a name="image-models-gemini"></a>

### Gemini

`generationConfig.imageConfig`：

- `output: "url"`。
- `imageSize` 可选 `1K`、`2K`、`4K`。全能图片3和全能图片3Vip 还支持 `8K`。
- `aspectRatio`：`21:9`、`16:9`、`3:2`、`4:3`、`5:4`、`1:1`、`4:5`、`3:4`、`2:3`、`9:16`。

<a name="image-models-gpt-image"></a>

### GPT Image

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

<a name="image-models-seedream"></a>

### Seedream

<a name="image-models-seedream-55-怎么选"></a>

#### Seedream 5.5 怎么选

| 需求 | 请求 `model` | `size` | `aspect_ratio` | 参考积分/张 |
| --- | --- | --- | --- | ---: |
| 常规 2K，三款中最便宜 | [`seedream-5.5`](#async-openai-image-tasks-seedream-55) | `2K` | 固定比例 | 12 |
| 需要 3K 或 1K 预设 | [`seedream-5.5-office`](#async-openai-image-tasks-固定比例) | `1K`、`2K`、`3K` | 固定比例 | 1K、2K 为 14.4，3K 为 21 |
| 自由比例、长图或指定宽高 | [`seedream-5.5-office-size`](#async-openai-image-tasks-自定义尺寸) | `宽x高`，无 `3K` 档 | 省略 | 14.4 |

三款 Seedream 5.5 都无需在 `prompt` 末尾追加比例。普通版和 Office 用 `aspect_ratio` 指定比例，Office Size 用 `size` 指定宽高。

固定比例可选 `9:16`、`2:3`、`3:4`、`1:1`、`4:3`、`3:2`、`16:9`、`21:9`。不接受 `auto` 或 `9:21`。

<a name="image-models-seedream-55-office"></a>

#### Seedream 5.5 Office

Office 和 Office Size 的提示词去掉首尾空白后限 1 至 5,000 个字符。最多使用 6 张公网参考图。Office 预设默认选 `2K` 和 `1:1`。

需要 `3K` 横图时，用 Office 传 `size: "3K"` 和 `aspect_ratio: "16:9"`。需要精确的 `3840x2160` 时，用 Office Size 传 `size: "3840x2160"`。

自定义尺寸用小写 `x` 分隔宽高，须同时满足以下条件，边界值均有效。

- 宽和高均为 1 至 8192 的整数。
- 总像素为 921,600 至 8,294,400，即宽乘以高。
- 宽高比为 `1:16` 至 `16:1`，如 `512x8192` 或 `8192x512`。

这些限制只用于自定义尺寸。`3072x3072` 超出总像素上限。需要 3K 方图时，选 Office 的 `3K` 和 `1:1`。自定义尺寸统一按每张 14.4 积分估算，不按面积分档。

<a name="async-image-tasks"></a>

## Gemini 异步生图

使用 [接入入口](#quickstart) 的 `ASYNC_BASE`，从 [生图模型与参数](#image-models) 选择路径中的模型：

```text
POST /v1beta/models/{model}:generateContent
```

<a name="async-image-tasks-常规生图"></a>

### 常规生图

以下用全能图片3（`gemini-nano-banana-3`）生成透明背景 PNG。使用全能图片3Vip 时，将路径中的模型 ID 换为 `gemini-nano-banana-3-vip`，请求体相同。

```json
{
  "contents": [
    {
      "role": "user",
      "parts": [
        { "text": "保留参考产品的结构与材质，生成带 Alpha 通道的透明背景 PNG。" },
        {
          "inlineData": {
            "mimeType": "image/png",
            "data": "https://example.com/reference.png"
          }
        }
      ]
    }
  ],
  "generationConfig": {
    "responseModalities": ["IMAGE"],
    "imageConfig": {
      "output": "url",
      "aspectRatio": "1:1",
      "imageSize": "2K",
      "background": "TRANSPARENT"
    },
    "thinkingConfig": {
      "thinkingLevel": "MEDIUM"
    }
  }
}
```

文生图只保留文本 part；多参考图逐项加入 `parts`。心宝异步接口的 `inlineData.data` 使用公网图片 URL，`mimeType` 与图片格式保持一致。

全能图片3和全能图片3Vip 可通过 `imageConfig.background` 选择 `TRANSPARENT`、`AUTO` 或 `OPAQUE`，通过 `thinkingConfig.thinkingLevel` 选择 `MINIMAL`、`MEDIUM` 或 `HIGH`。可选尺寸见 [Gemini 通用参数](#image-models-gemini)。

<a name="async-image-tasks-高清放大"></a>

### 高清放大

全能图片3和全能图片3Vip 也可以放大一张图片。以下示例提交到 `POST /v1beta/models/gemini-nano-banana-3-vip:generateContent`。

```json
{
  "contents": [
    {
      "role": "user",
      "parts": [
        { "inlineData": { "mimeType": "image/webp", "data": "https://example.com/product.webp" } }
      ]
    }
  ],
  "generationConfig": {
    "responseModalities": ["IMAGE"],
    "imageConfig": { "output": "url", "task": "UPSCALE", "imageSize": "4K" }
  }
}
```

`parts` 只放一张公网图片，`mimeType` 使用实际的 `image/jpeg`、`image/png` 或 `image/webp`。`imageSize` 只选 `2K`、`4K` 或 `8K`。省略文本、`aspectRatio`、`background` 和 `thinkingConfig`。

提交响应、轮询与图片结果见 [异步生图任务流](#async-tasks)。

<a name="async-openai-image-tasks"></a>

## GPT Image 与 Seedream 异步生图

使用 [接入入口](#quickstart) 的 `ASYNC_BASE`：

```text
POST /v1/images/generations
```

模型 ID、尺寸与质量见 [生图模型与参数](#image-models)。

<a name="async-openai-image-tasks-gpt-image"></a>

### GPT Image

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

<a name="async-openai-image-tasks-seedream-通用字段"></a>

### Seedream 通用字段

常规 2K 选最便宜的 `seedream-5.5`。固定比例需要 3K 选 `seedream-5.5-office`。自由比例选 `seedream-5.5-office-size`，无 3K 档。详见[三款 5.5 的参数和参考积分](#image-models-seedream-55-怎么选)。

每次生成一张。传非空 `prompt`、`response_format: "url"`、`n: 1` 和 `watermark: false`，省略 `quality`。参考图用 `image` 数组，最多 6 个公网 HTTP(S) URL。单张也用数组，文生图省略 `image`。

<a name="async-openai-image-tasks-seedream-50"></a>

### Seedream 5.0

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

<a name="async-openai-image-tasks-seedream-55"></a>

### Seedream 5.5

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

<a name="async-openai-image-tasks-seedream-55-office"></a>

### Seedream 5.5 Office

按[预设与自定义尺寸规则](#image-models-seedream-55-office)选择请求。两种写法都省略 `resolution` 和 `ratio`。

<a name="async-openai-image-tasks-固定比例"></a>

#### 固定比例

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

<a name="async-openai-image-tasks-自定义尺寸"></a>

#### 自定义尺寸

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

<a name="async-openai-image-tasks-结果"></a>

### 结果

提交后保存任务 ID，按 [异步生图任务流](#async-tasks) 查询。成功结果为 `result.data` 数组，图片地址位于 `result.data[*].url`；批量响应中位于 `items[*].result.data[*].url`。

<a name="async-tasks"></a>

## 异步生图任务流

Gemini、GPT Image、Seedream 共用以下任务接口，Base URL 为 [接入入口](#quickstart) 中的 `ASYNC_BASE`。

<a name="async-tasks-提交响应"></a>

### 提交响应

创建任务通常返回 `202 Accepted`：

```json
{
  "id": "img_example",
  "status": "accepted",
  "polling_url": "/v1/tasks/img_example",
  "content_url": "/v1/tasks/img_example/content"
}
```

保存非空 `id`，以及返回的查询、内容地址；相对地址按提交所用 Base URL 解析。兼容响应时，ID 也可能位于顶层或 `data` 下的 `task_id`、`taskId`。

<a name="async-tasks-查询"></a>

### 查询

- 单任务：`GET /v1/tasks/{id}`。
- 多任务：`POST /v1/tasks/batch-get`，每次 `1–100` 个 ID。

```json
{
  "ids": ["img_a", "img_b"]
}
```

批量响应通过 `items[*].id` 关联原任务；`items[*]` 是任务快照，`next_poll_after_ms` 表示建议查询间隔。按服务端的 `next_poll_after_ms` 或 `Retry-After` 等待，缺省可每 `10s` 查询一次。只查询仍未结束的任务。

| 状态 | 处理 |
| --- | --- |
| `accepted`、`queued`、`running` | 继续查询 |
| `succeeded` | 提取结果 URL |
| `failed` | 读取 `error.code`、`error.message`，停止查询 |
| `uncertain` | 结果不确定，核对远端任务后再决定是否重新提交 |
| `not_found` | 核对任务 ID 与 Key，也可能表示该 Key 无权查看 |

缺少快照或返回未知状态时保留任务 ID，明确报告响应不完整，不能视为生成成功。等待超时后仍可用原 ID 继续查询。

<a name="async-tasks-图片结果"></a>

### 图片结果

| 模型族 | 成功任务中的 URL |
| --- | --- |
| Gemini | 跳过 `thought: true` 的 part，再读取 `candidates[*].content.parts[*].inlineData.data` |
| GPT Image、Seedream | `result.data[*].url` |

批量响应在 `items[*]` 内使用同样路径。需要首图时，可在成功后请求 `content_url` 或 `GET /v1/tasks/{id}/content`：`302` 的 `Location` 为图片地址；`409 task_not_ready` 表示结果尚未就绪。

取得非空结果 URL 才算生成完成。下载外部图片时，API 鉴权头仅发送给已配置的 API 入口。

<a name="video-generation"></a>

## 视频 API

Base URL 与鉴权见 [接入准备](#quickstart)。下表按显示名称列出请求体中的 `model` 值。

<a name="video-generation-模型与输入"></a>

### 模型与输入

| API `model` | 显示名称 | 分辨率 | 输入能力 | 请求格式 |
| --- | --- | --- | --- | --- |
| `seedance-2.0-480p` / `seedance-2.0-720p` | 全能视频S2 | `480p` / `720p` | 文本、图、视频、音频参考；首尾帧 | [content](#video-doubao-content) |
| `seedance-2.0-fast-480p` / `seedance-2.0-fast-720p` | 全能视频S2 Fast | `480p` / `720p` | 文本、图、视频、音频参考；首尾帧 | [content](#video-doubao-content) |
| `seedance-2.5-480p` / `seedance-2.5-720p` | 全能视频S2.5 | `480p` / `720p` | 文本、图、视频、音频参考；首尾帧 | [content](#video-doubao-content) |
| `ty25-seedanceflash-2.5-480p` / `ty25-seedanceflash-2.5-720p` | SD2.5flash特价 | `480p` / `720p` | 文本、图、视频、音频参考 | [unified](#video-doubao-unified) |
| `ty25-seedance-2.5-480p` / `ty25-seedance-2.5-720p` / `ty25-seedance-2.5-1080p` | SD2.5pro特价 | `480p` / `720p` / `1080p` | 文本、图、视频、音频参考 | [unified](#video-doubao-unified) |
| `ty25-sd25proc-720p` | SD2.5pro特价(次) | `720p` | 图、视频、音频参考；使用图参考请求体 | [unified](#video-doubao-unified) |
| `ty-sd2fastc` | SD2.0fast特价(次) | `480p` / `720p` | 文本、图、视频、音频参考 | [unified](#video-doubao-unified) |
| `ty-sd2proc` | SD2.0pro特价(次) | `480p` / `720p` | 文本、图、视频、音频参考 | [unified](#video-doubao-unified) |
| `tyom-gemini-omni-1.2-flash-720p` / `tyom-gemini-omni-1.2-flash-1080p` / `tyom-gemini-omni-1.2-flash-4k` | O Flash1.2(次) | `720p` / `1080p` / `4K` | 文本、图、视频参考 | [unified](#video-doubao-unified) |
| `ty-minimaxh3` | MiniMax H3(次) | `2K` | 文本、图、音频参考 | [unified](#video-doubao-unified) |
| `tyh3-minimaxh3v-768p` / `tyh3-minimaxh3v-2k` | MiniMax H3V Pro(次) | `768p` / `2K` | 文本、图、视频、音频参考 | [unified](#video-doubao-unified) |
| `tyw3-wan3.0-720p` / `tyw3-wan3.0-1080p` / `tyw3-wan3.0vip-720p` / `tyw3-wan3.0vip-1080p` | Wan3.0 | `720p` / `1080p` | 文本、图、视频、音频参考 | [unified](#video-doubao-unified) |
| `tyw3-wan3c-720p` | Wan3.0特价(次) | `720p` | 文本、图、视频、音频参考 | [unified](#video-doubao-unified) |
| `tyw3-wan4.0-480p` / `tyw3-wan4.0-720p` / `tyw3-wan4.0-1080p` | HappyWan（全参版） | `480p` / `720p` / `1080p` | 文本、图、视频、音频参考 | [unified](#video-doubao-happywan) |
| `tyw3a-wan4.0-720p` / `tyw3a-wan4.0-1080p` | HappyWan（图音版） | `720p` / `1080p` | 文本、图、音频参考 | [unified](#video-doubao-happywan) |
| `tyw3-wan4c-480p` / `tyw3-wan4c-720p` | HappyWan特价(次) | `480p` / `720p` | 文本、图、视频、音频参考 | [unified](#video-doubao-happywan) |
| `tyau-seed-audio-1.5` | 视频配音 Seed Audio 1.5 | 省略 | 一段视频，可附参考音频 | [视频配音](#video-doubao-视频配音) |

Magi-2 的 `ty-magi2c-720p` 和 `ty-magi2c-1080p` 仅用于识别历史任务。

生成视频时，`content` 族将分辨率写进 `model`，`unified` 族同时传对应的 `resolution`。`ty-sd2proc`、`ty-sd2fastc` 仅靠该字段区分分辨率。Wan VIP 也传物理分辨率 `720p` 或 `1080p`。

两种生成格式均使用整数秒 `duration`。视频配音使用[独立请求体](#video-doubao-视频配音)，省略时长、比例和分辨率。

比例使用 `ratio`（content）或 `aspect_ratio`（unified）：

- 常用值：`21:9`、`16:9`、`4:3`、`1:1`、`3:4`、`9:16`。
- `ty25-sd25proc-720p` 与 O Flash1.2 使用 `16:9` / `9:16`。
- Wan 使用 `16:9`、`4:3`、`1:1`、`3:4`、`9:16`。

<a name="video-generation-提交与查询"></a>

### 提交与查询

```text
POST /v1/videos
GET /v1/videos/{id}
```

1. 按 [请求体](#video-doubao) 提交 JSON。素材使用公网 HTTP(S) 地址，配音素材仅用 HTTPS。
2. HTTP `200` / `202` 后，从根对象或 `data` 中读取 `id`、`task_id`、`video_id`、`taskId`、`videoId`，保存任务 ID。
3. 查询同一任务，按响应的 `Retry-After` 控制查询频率；查询超时或未知状态时保留 ID，以便后续重查。
4. 成功状态并取得结果 URL 后才完成交付；失败时保留任务 ID 与错误信息。

<a name="video-generation-状态与结果"></a>

### 状态与结果

先核对返回的任务 ID，忽略属于其他任务的结果。响应有 `data` 对象时先读取它，否则读取根对象。状态兼容 `status` / `state`，进度兼容 `progress` / `percentage` / `percent`。还可回退到嵌套 `data` 或根对象的同名字段。

| 小写后的状态 | 含义 |
| --- | --- |
| 包含 `success` 或 `complet`，或等于 `succeeded` | 成功 |
| 包含 `fail`、`error` 或 `cancel` | 失败 |
| 包含 `queue` 或 `wait` | 排队 |
| `running`、`in_progress`、`processing` | 运行中 |

其余状态保留原值继续查询；`progress: 100` 本身不表示已取得结果。错误字段兼容 `error`、`fail_reason`、`failReason`。

视频 URL 按以下范围解析：

1. 当前对象的 `video_url`、`url`、`videoUrl`、`result_url`、`resultUrl`。
2. 其 `content`、`detail`、`data`、`output` 内的 `video_url`、`url`、`result_url`、`resultUrl`。
3. 根对象 `detail`、`output` 内的同类字段。

Seed Audio 1.5 也可能只返回音频。没有视频地址时，依次读取当前对象的 `audio_url`、其 `data.audio_url` 和根对象的 `audio_url`。按下载内容识别音频或视频。

`results` 为数组时保留全部有效 `results[*].url`。从最终 URL 下载产物，[ComfyUI 与 PSD](#comfyui) 按各自的媒体类型解析结果。

<a name="video-doubao"></a>

## 视频请求体

模型与任务查询见 [视频 API](#video-generation)，Base URL 与鉴权见 [接入准备](#quickstart)。以下 JSON 均提交到 `POST /v1/videos`。将示例 URL 替换为公网素材地址，配音素材必须使用 HTTPS。

<a name="video-doubao-content"></a>

### content

用于 `seedance-2.0-*`、`seedance-2.0-fast-*`、`seedance-2.5-*`，精确 ID 见模型表。字段为 `model`、`prompt`、整数秒 `duration`、比例字符串 `ratio`、布尔值 `generate_audio`、数组 `content`。

`content` 按图 → 视频 → 音频 → 文本排列，同类素材保持顺序：

| 素材 | `type` / `role` | URL 字段 | `subject_type` |
| --- | --- | --- | --- |
| 图片 | `image_url` / `reference_image` | `image_url: { "url": "…" }` | `generic` 或真人参考的 `person` |
| 视频 | `video_url` / `reference_video` | `video_url: { "url": "…" }` | 通常省略；真人参考用 `person` |
| 音频 | `audio_url` / `reference_audio` | `audio_url: { "url": "…" }` | 省略 |
| 文本 | `text`，省略 `role` | `text: "提示词"` | 省略 |

```json
{
  "model": "seedance-2.0-fast-720p",
  "prompt": "保持产品外观，镜头缓慢推近。",
  "duration": 10,
  "ratio": "16:9",
  "generate_audio": true,
  "content": [
    { "type": "image_url", "role": "reference_image", "subject_type": "generic", "image_url": { "url": "https://example.com/product.png" } },
    { "type": "text", "text": "保持产品外观，镜头缓慢推近。" }
  ]
}
```

纯文生只保留文本项。首尾帧模式改用以下图片项，再追加文本项；首帧必选，尾帧可选，省略 `subject_type`：

```json
[
  { "type": "image_url", "role": "first_frame", "image_url": { "url": "https://example.com/first.png" } },
  { "type": "image_url", "role": "last_frame", "image_url": { "url": "https://example.com/last.png" } }
]
```

<a name="video-doubao-unified"></a>

### unified

本节适用于模型表中标为 unified 的路由。核心字段为 `model`、非空 `prompt`、整数秒 `duration`、比例字符串 `aspect_ratio`、分辨率字符串 `resolution`。[模型表](#video-generation)

| 可选字段 | 类型 |
| --- | --- |
| `reference_image_urls` | 图片 URL 字符串数组 |
| `reference_videos` | 视频 URL 字符串数组 |
| `reference_audios` | 音频 URL 字符串数组；O Flash1.2 省略 |
| `audio` | 控制生成声音的布尔值；`ty-minimaxh3`、`tyh3-*` 省略 |

空素材数组省略；纯文生省略全部参考字段。各类素材是否支持按模型表选择。`ty25-sd25proc-720p` 使用含 `reference_image_urls` 的图参考请求体。

分辨率与请求 ID 对应，保留枚举大小写：H3 / H3V 的高分辨率为 `"2K"`，O Flash1.2 的 4K 请求为 `model: "tyom-gemini-omni-1.2-flash-4k"`、`resolution: "4K"`。Wan VIP 使用 `tyw3-wan3.0vip-720p` / `tyw3-wan3.0vip-1080p`，`resolution` 仍传 `"720p"` / `"1080p"`。

O Flash1.2 的 `duration` 为 3 至 15 的整数，`aspect_ratio` 为 `"16:9"` 或 `"9:16"`。H3V 有参考视频时，要求 `ceil(参考视频秒数) + duration ≤ 25`。H3V 的片段时长需在提交前取得，不随请求体发送。

SD2.5flash 特价和 SD2.5pro 特价支持生成 5 至 30 秒，最多输入 10 张图、5 段视频、5 段音频，合计 20 项。

```json
{
  "model": "ty25-seedance-2.5-480p",
  "prompt": "保持参考图中的产品，参考视频运镜与音频生成广告片。",
  "duration": 5,
  "aspect_ratio": "9:16",
  "resolution": "480p",
  "reference_image_urls": ["https://example.com/product.png"],
  "reference_videos": ["https://example.com/motion.mp4"],
  "reference_audios": ["https://example.com/sound.mp3"],
  "audio": true
}
```

O Flash1.2 视频参考示例（`audio` 控制生成声音，参考音频字段省略）：

```json
{
  "model": "tyom-gemini-omni-1.2-flash-1080p",
  "prompt": "保留主体动作，将场景调整为温暖的黄昏。",
  "duration": 10,
  "aspect_ratio": "9:16",
  "resolution": "1080p",
  "reference_videos": ["https://example.com/input.mp4"],
  "audio": true
}
```

<a name="video-doubao-happywan"></a>

#### HappyWan

三个版本都用 `unified` 格式，生成时长为 5 至 45 秒。按[模型表](#video-generation-模型与输入)选择与 `resolution` 对应的完整 ID。下表列出每次提交的参考素材上限。

| 版本 | 分辨率 | 图片 | 视频 | 音频 | 合计 | 计费单位 |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| 全参版 | `480p`、`720p`、`1080p` | 50 | 10 | 10 | 70 | 输出秒数 |
| 图音版 | `720p`、`1080p` | 50 | 0 | 10 | 60 | 输出秒数 |
| 特价版 | `480p`、`720p` | 50 | 10 | 10 | 70 | 次 |

参考视频每段 2 至 30 秒，共计最多 30 秒。参考音频每段 2 至 45 秒，共计最多 45 秒。两类素材分别累计，请求体只传素材 URL。

<a name="video-doubao-happywan-全参版与特价版"></a>

##### HappyWan 全参版与特价版

全参版示例同时使用图片、视频和音频。改用特价版 480p 时，只需将本例的 `model` 换为 `tyw3-wan4c-480p`。

```json
{
  "model": "tyw3-wan4.0-480p",
  "prompt": "参考视频的运镜与音频节奏，保持产品外观。",
  "duration": 10,
  "aspect_ratio": "16:9",
  "resolution": "480p",
  "reference_image_urls": ["https://example.com/product.png"],
  "reference_videos": ["https://example.com/motion.mp4"],
  "reference_audios": ["https://example.com/sound.mp3"],
  "audio": true
}
```

<a name="video-doubao-happywan-图音版"></a>

##### HappyWan 图音版

图音版省略 `reference_videos`。有参考视频时选择全参版或特价版。

```json
{
  "model": "tyw3a-wan4.0-720p",
  "prompt": "保留咖啡杯的外观，镜头随音乐缓慢推近。",
  "duration": 10,
  "aspect_ratio": "9:16",
  "resolution": "720p",
  "reference_image_urls": ["https://example.com/product.png"],
  "reference_audios": ["https://example.com/sound.mp3"],
  "audio": true
}
```

<a name="video-doubao-视频配音"></a>

### 视频配音

Seed Audio 1.5 使用 `tyau-seed-audio-1.5`。在 `reference_videos` 中传一段 4 至 120 秒的视频，可附最多 5 段参考音频，每段 2 至 30 秒。素材地址均须为公网 HTTPS URL。省略 `duration`、`resolution`、`aspect_ratio` 和 `audio`。

提示词不能为空。`@1` 指视频，`@2` 起按顺序引用参考音频。提交时保留数字编号。计算长度时，将 `@1` 按 `@Video1`、`@2` 按 `@Audio1` 计入，以此类推。展开后最多 9,400 个字符。

没有参考音频时，使用 `voice_translation`，指定中文并省略 `reference_audios`。

```json
{
  "model": "tyau-seed-audio-1.5",
  "mode": "voice_translation",
  "target_language": "zh",
  "prompt": "为 @1 配中文旁白，语气自然，停顿与画面同步。",
  "reference_videos": ["https://example.com/film.mp4"]
}
```

提供参考音频时，使用 `voice_video`，省略 `target_language`。

```json
{
  "model": "tyau-seed-audio-1.5",
  "mode": "voice_video",
  "prompt": "为 @1 配音，旁白音色参考 @2。",
  "reference_videos": ["https://example.com/film.mp4"],
  "reference_audios": ["https://example.com/voice.wav"]
}
```

用 `GET /v1/videos/{id}` 查询。任务成功后按[状态与结果](#video-generation-状态与结果)读取视频地址或单独的 `audio_url`。

<a name="comfyui"></a>

## ComfyUI 与 PSD API

Base URL 与鉴权见 [接入准备](#quickstart)。以下任务均使用 `POST /v1/videos` 提交、`GET /v1/videos/{id}` 查询；示例 URL 替换为公网可访问的实际素材地址。

<a name="comfyui-comfyui-工作流"></a>

### ComfyUI 工作流

请求字段为 `model`、`prompt: "."`、`nodeInfoList`，以及表中指定的 `instanceType`。`nodeInfoList` 是对象数组；每项的 `nodeId`、`fieldName`、`fieldValue` 均为字符串，数字和布尔值也转为字符串。可选 `description` 为节点说明。

下表以 `nodeId/fieldName` 表示节点键：

| API `model` | `instanceType` | 节点与 `fieldValue` | 产物 |
| --- | --- | --- | --- |
| `gqfd` 高清放大 | `"plus"` | `308/image`：图 URL；`306/value`：`"false"`（4K 配置） | 图片 |
| `yjqz` 一键去噪 | `"plus"` | `58/image`：图 URL；`104/value`：去噪强度数字字符串，如 `"0.5"`；`105/value`：人像开关 `"true"` / `"false"` | 图片 |
| `qwkt` 精准抠图 | 省略 | `470/image`：图 URL；`506/text`：实际抠图提示词，如 `抠出水杯，移除背景，输出透明PNG` | 透明 PNG |
| `tmkt` 透明抠图 | 省略 | `1/image`：图 URL，`76/text`：产品名，`83/text`：补充说明，可为 `""`，`88/value`：`"false"`（1K）或 `"true"`（2K） | 透明 PNG |
| `qndg` 全能打光 | 省略 | `29/image`：图 URL；`43/value`：`"false"`（1K）/ `"true"`（2K）；`37/text`：灯光提示词；`38/text`：补充提示词，可为 `""`；`44/value`：光照强度数字字符串，如 `"1"` | 图片 |
| `sdsp` 深度视频 | 省略 | `1/video`：视频 URL | 视频 |

```json
{
  "model": "qndg",
  "prompt": ".",
  "nodeInfoList": [
    { "nodeId": "29", "fieldName": "image", "fieldValue": "https://example.com/portrait.png" },
    { "nodeId": "43", "fieldName": "value", "fieldValue": "false" },
    { "nodeId": "37", "fieldName": "text", "fieldValue": "柔和的侧面自然光。" },
    { "nodeId": "38", "fieldName": "text", "fieldValue": "" },
    { "nodeId": "44", "fieldName": "value", "fieldValue": "1" }
  ]
}
```

任务 ID、状态与错误字段按 [统一任务查询](#video-generation) 解析。图片工作流保留全部 `results[*].url`；`sdsp` 取普通视频 URL 字段，或单项 `results[0].url`。成功状态和对应媒体 URL 都存在后再下载产物。

<a name="comfyui-psd-分层"></a>

### PSD 分层

`layering-v2` 使用独立请求体，产物为 PSD：

```json
{
  "model": "layering-v2",
  "prompt": "分层",
  "input_reference": "https://example.com/poster.png",
  "text_editable": true,
  "subject_protect_flag": false,
  "ori_lang": "ch"
}
```

`input_reference` 为单张图 URL 字符串；`text_editable`、`subject_protect_flag` 为 JSON 布尔值。`ori_lang` 可用 `ch`、`chinese_cht`、`en`、`japan`、`korean`。

创建后保存根字段 `id`。查询根字段 `status`：`queued` 为排队、`in_progress` 为运行中、`completed` 为成功、`failed` 为失败；未知状态时保留 ID 与原始响应以便重查。

成功后依次从 `url`、`video_url`、`result_url`、`metadata.meitu.psd_url` 取得 PSD 下载地址。`metadata.meitu.project_json` 是独立的项目数据，按原结构保留；`video_url` 在此模型中仍指向 PSD 产物。
