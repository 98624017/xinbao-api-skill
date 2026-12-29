<!-- 由 python3 scripts/build_api_docs.py 生成。 -->

# 心宝 API 接入参考

版本 `v0.6.0` · `2026-12-29` · [Skill (skills.sh)](https://skills.sh/98624017/xinbao-api-skill/xinbao-api)

## 最近更新（Changelog）

### 新增

- [Midjourney](#async-openai-image-tasks-midjourney) 和 [Muse image 2.0](#async-openai-image-tasks-muse-image-20) 接入异步生图。Midjourney 支持版本选择、手动参数和多张候选图。
- [Muse video 2.0](#video-doubao-muse-video-20) 提供按秒和按次两条 720p 路由。图片、视频、音频参考合计最多 10 项。

### 迁移与计价

- [可灵 4.5 预览](#video-doubao-可灵-45-预览) 改用 480p 或 1080p 按秒路由，最多直传 9 张有序原图。旧按次 ID 仅用于历史任务。
- [Seedream 5.5 Office](#async-openai-image-tasks-固定比例) 最低档改传 `1.5K`。MiniMax H3V 的 `-2k` 路由改传 `1080p`。普通 Wan3.0 的 1080p 档移除 `3:4`。[视频选型](#video-generation-模型与输入)
- [官方 SD2.6Flash](#video-generation-全能视频-sd) 每输出秒 15.6 积分，含参考视频时为 22.8 积分。[SD2.6flash 特价按秒版](#video-generation-sd-特价) 的模型 ID 仍为 `ty25-seedanceflash-2.5-720p`。

## 目录

- [接入入口](#quickstart)
- [多模态聊天](#multimodal-chat)
- [生图模型与参数](#image-models)
- [Gemini 异步生图](#async-image-tasks)
- [GPT Image、Seedream、Midjourney 与 Muse 异步生图](#async-openai-image-tasks)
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
| `MAIN_BASE` | `https://api.xinbao-ai.com` | 聊天、视频与音频生成、图片工具、PSD 分层 |
| `ASYNC_BASE` | `https://async.xinbao-ai.com` | 异步生图与图片任务查询 |

<a name="quickstart-端点"></a>

### 端点

| 能力 | Base | 方法与路径 |
| --- | --- | --- |
| 多模态聊天 | `MAIN_BASE` | `POST /v1/chat/completions` |
| Gemini 异步生图 | `ASYNC_BASE` | `POST /v1beta/models/{model}:generateContent` |
| GPT Image、Seedream、Midjourney、Muse 异步生图 | `ASYNC_BASE` | `POST /v1/images/generations` |
| 生图单任务查询 | `ASYNC_BASE` | `GET /v1/tasks/{id}` |
| 生图批量查询 | `ASYNC_BASE` | `POST /v1/tasks/batch-get` |
| 生图首图跳转 | `ASYNC_BASE` | `GET /v1/tasks/{id}/content` |
| 视频与音频生成、图片工具、PSD 分层提交 | `MAIN_BASE` | `POST /v1/videos` |
| 视频与音频生成、图片工具、PSD 分层查询 | `MAIN_BASE` | `GET /v1/videos/{id}` |

异步生图与视频生成的参考素材使用公网 HTTP(S) URL，Seed Audio 1.5 的素材使用公网 HTTPS 直链。提交响应中的相对 `polling_url`、`content_url` 按提交所用 Base URL 解析。`/v1/videos` 的结果类型由具体模型决定。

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
- 结构化输出再按目标 schema 校验。响应中的 `model` 可能与请求 ID 不同。

<a name="image-models"></a>

## 生图模型与参数

Gemini 把模型 ID 写入[请求路径](#async-image-tasks)。GPT Image、Seedream、Midjourney 和 Muse 把模型 ID 写入[请求体](#async-openai-image-tasks)的 `model` 字段。

<a name="image-models-模型与输出参数"></a>

### 模型与输出参数

| 模型 ID | 模型名称 | 输出参数 |
| --- | --- | --- |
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
| `seedream-5.5-office` | Seedream 5.5 Office | 固定比例，可选 `1.5K`、`2K`、`3K` |
| `seedream-5.5-office-size` | Seedream 5.5 Office Size | 自由比例，指定宽高，无 `3K` 档 |
| `mj_fast_imagine` | [Midjourney](#async-openai-image-tasks-midjourney) | `size` 传比例，`quality` 传 `sd` 或 `hd`，可返回多张候选图 |
| `muse-image-2.0` | [Muse image 2.0](#async-openai-image-tasks-muse-image-20) | `size` 传 `1K`、`2K` 或 `4K`，`aspect_ratio` 传固定比例 |

各模型均可使用文本或参考图生成图片。模型可用性以当前账号的 API 响应为准。

<a name="image-models-gemini"></a>

### Gemini

`generationConfig.imageConfig`：

- `output: "url"`。
- `imageSize` 可选 `1K`、`2K`、`4K`。全能图片3和全能图片3Vip 还支持 `8K`。
- `aspectRatio`：`21:9`、`16:9`、`3:2`、`4:3`、`5:4`、`1:1`、`4:5`、`3:4`、`2:3`、`9:16`。

<a name="image-models-全能图片2-lite-迁移"></a>

#### 全能图片2 lite 迁移

全能图片2 lite（`gemini-3.1-flash-lite-image`）转为兼容项，停止日常维护。已有集成应尽快改用全能图片2，在 `ASYNC_BASE` 提交 `POST /v1beta/models/gemini-3.1-flash-image-preview:generateContent`。按 Gemini 请求格式传参，已受理任务继续用原任务 ID 查询。[Gemini 请求格式](#async-image-tasks-常规生图) · [任务查询](#async-tasks-查询)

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
| 需要 1.5K 或 3K 预设 | [`seedream-5.5-office`](#async-openai-image-tasks-固定比例) | `1.5K`、`2K`、`3K` | 固定比例 | 1.5K、2K 为 14.4，3K 为 21 |
| 自由比例、长图或指定宽高 | [`seedream-5.5-office-size`](#async-openai-image-tasks-自定义尺寸) | `宽x高`，无 `3K` 档 | 省略 | 14.4 |

普通版和 Office 用 `aspect_ratio` 指定比例，Office Size 用 `size` 指定宽高。[三款模型的提示词与请求示例](#async-openai-image-tasks-seedream-55)

固定比例可选 `9:16`、`2:3`、`3:4`、`1:1`、`4:3`、`3:2`、`16:9`、`21:9`。不接受 `auto` 或 `9:21`。

<a name="image-models-seedream-55-office"></a>

#### Seedream 5.5 Office

Office 和 Office Size 的提示词去掉首尾空白后限 1 至 5,000 个字符。最多使用 6 张公网参考图。

需要 `3K` 横图时，用 Office 传 `size: "3K"` 和 `aspect_ratio: "16:9"`。需要精确的 `3840x2160` 时，用 Office Size 传 `size: "3840x2160"`。

自定义尺寸统一按每张 14.4 积分估算。单边、总像素和宽高比限制见 [Office Size 支持范围](#async-openai-image-tasks-自定义尺寸)。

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

## GPT Image、Seedream、Midjourney 与 Muse 异步生图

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

<a name="async-openai-image-tasks-seedream-55-office"></a>

### Seedream 5.5 Office

Office 和 Office Size 的 `prompt` 只写画面描述或编辑指令。两种请求均省略 `resolution` 和 `ratio`。[Office 参数](#image-models-seedream-55-office)

<a name="async-openai-image-tasks-固定比例"></a>

#### 固定比例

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

<a name="async-openai-image-tasks-自定义尺寸"></a>

#### 自定义尺寸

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

<a name="async-openai-image-tasks-midjourney"></a>

### Midjourney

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

任务成功后按顺序读取 `result.data[*].url`，保留[全部图片结果](#async-tasks-图片结果)。

<a name="async-openai-image-tasks-muse-image-20"></a>

### Muse image 2.0

`muse-image-2.0` 用于生成静态图，参考价为 9 积分/张。生成视频请用 [Muse video 2.0](#video-doubao-muse-video-20)。

`size` 可选 `1K`、`2K`、`4K`，`aspect_ratio` 可选 `1:1`、`3:4`、`4:3`、`9:16`、`16:9`、`21:9`。

`prompt` 填非空描述或编辑指令。文生图省略 `image`，有参考图时按原顺序传最多 6 个公网 HTTP(S) URL。省略 `quality`、`n`、`watermark`。需要透明背景时可用 [GPT Image](#async-openai-image-tasks-gpt-image)。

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

<a name="async-openai-image-tasks-结果"></a>

### 结果

提交后保存任务 ID，按 [异步生图任务流](#async-tasks) 查询。成功结果为 `result.data` 数组，图片地址位于 `result.data[*].url`；批量响应中位于 `items[*].result.data[*].url`。

<a name="async-tasks"></a>

## 异步生图任务流

Gemini、GPT Image、Seedream、Midjourney 和 Muse 生图共用以下任务接口，Base URL 为 [接入入口](#quickstart) 中的 `ASYNC_BASE`。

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
| GPT Image、Seedream、Midjourney、Muse image 2.0 | `result.data[*].url` |

Midjourney 一次请求可能返回多张候选图。按顺序保留全部有效 URL。若只返回一张拼合图，按一张图片处理。

批量响应在 `items[*]` 内使用同样路径。需要首图时，可在成功后请求 `content_url` 或 `GET /v1/tasks/{id}/content`：`302` 的 `Location` 为图片地址；`409 task_not_ready` 表示结果尚未就绪。

取得非空结果 URL 才算生成完成。下载外部图片时，API 鉴权头仅发送给已配置的 API 入口。

<a name="video-generation"></a>

## 视频 API

提交到 `POST /v1/videos` 时，`model` 使用下表中的完整 ID。Base URL 与鉴权见[接入准备](#quickstart)。

<a name="video-generation-模型与输入"></a>

### 模型与输入

生成视频时，`resolution` 填与模型 ID 匹配的分辨率，`duration` 填整数秒。Wan VIP 的 `resolution` 填 `720p` 或 `1080p`。[请求字段](#video-doubao-unified)

常用 `aspect_ratio` 为 `21:9`、`16:9`、`4:3`、`1:1`、`3:4`、`9:16`。以下模型的比例范围较窄。

- Muse video 2.0 和 Wan 系列通常支持 `16:9`、`4:3`、`1:1`、`3:4`、`9:16`。
- 普通 Wan3.0 的 `tyw3-wan3.0-1080p` 仅支持 `16:9`、`4:3`、`1:1`、`9:16`。需要 `3:4` 时可选普通 `720p` 或 VIP 两档。
- O Flash1.2 支持 `16:9` 和 `9:16`。

<a name="video-generation-全能视频-sd"></a>

#### 全能视频 SD

表中参考素材数量依次为图片、视频、音频和合计上限。

| 模型名称 | API `model` | 分辨率 | 输出秒数 | 图 / 视频 / 音频 / 合计 | 参考积分/输出秒 |
| --- | --- | --- | --- | --- | --- |
| 全能官SD2Mini | `ty-sdmini-2.0-office-480p` / `ty-sdmini-2.0-office-720p` | `480p` / `720p` | 5–15 | 9 / 3 / 3 / 15 | 9.6 / 15 |
| 全能官SD2Fast | `ty-sdfast-2.0-office-480p` / `ty-sdfast-2.0-office-720p` | `480p` / `720p` | 5–15 | 9 / 3 / 3 / 15 | 15 / 24 |
| 全能官SD2.5 | `ty25-sd-2.5-office-480p` / `ty25-sd-2.5-office-720p` | `480p` / `720p` | 5–30 | 30 / 10 / 10 / 50 | 24 / 39 |
| 全能官SD2.5Flash | `ty25-sdflash-2.5-office-720p` | `720p` | 5–30 | 无视频 30 / 0 / 10 / 40，有视频 10 / 5 / 5 / 20 | 33 |
| 全能官SD2.6 | `ty25-sd-2.6-office-720p` | `720p` | 5–30 | 30 / 10 / 10 / 50 | 39，含参考视频时为 57 |
| 全能官SD2.6Flash | `ty25-sdflash-2.6-office-720p` | `720p` | 5–30 | 10 / 5 / 5 / 20 | 15.6，含参考视频时为 22.8 |

双分辨率模型的单价按表内分辨率顺序列出，含参考视频时仍按输出秒数计费。参考视频单段至少 2 秒。SD2Mini 和 SD2Fast 的单段及累计上限均为 15 秒，其他官方 SD 均为 30 秒。[请求示例](#video-doubao-全能视频-sd-示例)

<a name="video-generation-sd-特价"></a>

#### SD 特价

| 模型名称 | API `model` | 分辨率 | 输出秒数 | 图 / 视频 / 音频 / 合计 | 参考单价 |
| --- | --- | --- | --- | --- | --- |
| SD2.6pro特价(图音版) | `ty25a-seedance-2.6-720p` | `720p` | 5–30 | 10 / 5（依渠道） / 5 / 20 | 33 积分/输出秒 |
| SD2.6flash特价 | `ty25-seedanceflash-2.5-720p` | `720p` | 5–30 | 10 / 5 / 5 / 20 | 27 积分/秒 |
| SD2.5pro特价 | `ty25-seedance-2.5-480p` / `ty25-seedance-2.5-720p` / `ty25-seedance-2.5-1080p` | `480p` / `720p` / `1080p` | 5–30 | 10 / 5 / 5 / 20 | 480p 和 720p 为 33 积分/秒，1080p 为 48 积分/秒 |
| SD2.6flash特价(次) | `ty25-seedanceflashc-2.6-720p` | `720p` | 5–30 | 10 / 5 / 5 / 20 | 330 积分/次 |
| SD2.6pro特价(次) | `ty25-sd26proc-720p` | `720p` | 5–30 | 10 / 5 / 5 / 20 | 450 积分/次 |
| SD2.5pro特价(次) | `ty25-sd25proc-720p` | `720p` | 5–30 | 10 / 5 / 5 / 20 | 420 积分/次 |
| SD2.0pro特价(图文·次) | `ty-sd2pro2c` | `720p` | 5–15 | 9 / 0 / 0 / 9 | 120 积分/次 |
| SD2.0pro特价(次) | `ty-sd2proc` | `720p` | 5–15 | 9 / 3 / 3 / 15 | 330 积分/次 |

SD2.6flash 特价按秒版的请求 ID 为 `ty25-seedanceflash-2.5-720p`，保留其中的 `2.5`。SD2.6pro 特价图音版对 `reference_videos` 的支持因渠道而异。若接口拒绝参考视频，请确认素材要求或改用支持视频参考的模型。

`ty25-sd25proc-720p` 和 `ty25-sd26proc-720p` 支持纯文生和全部六种常用比例。参考视频单段至少 2 秒，`ty-sd2proc` 的单段及累计上限均为 15 秒，其余支持视频参考的 SD 特价路由均为 30 秒。

<a name="video-generation-其他视频与音频模型"></a>

#### 其他视频与音频模型

| API `model` | 模型名称 | 分辨率 | 输入能力 | 请求格式 |
| --- | --- | --- | --- | --- |
| `tyom-gemini-omni-1.2-flash-720p` / `tyom-gemini-omni-1.2-flash-1080p` / `tyom-gemini-omni-1.2-flash-4k` | O Flash1.2(次) | `720p` / `1080p` / `4K` | 文本、图、视频参考 | [unified](#video-doubao-unified) |
| `ty-minimaxh3` | Minimax H3(图音·次) | `2K` | 文本、图、音频参考 | [unified](#video-doubao-unified) |
| `tyh3-minimaxh3v-768p` / `tyh3-minimaxh3v-2k` | Minimax H3(全参·次) | `768p` / `1080p` | 文本、图、最多 1 段视频、音频参考 | [unified](#video-doubao-unified) |
| `ty25-kl4.5-480p` / `ty25-kl4.5-1080p` | 可灵4.5预览(图文) | `480p` / `1080p` | 文本、最多 9 张有序原图 | [可灵 4.5 预览](#video-doubao-可灵-45-预览) |
| `tymu-muse2-video-720p` / `tymu-muse2c-video-720p` | Muse video 2.0 / Muse video 2.0(次) | `720p` | 文本、图、视频、音频参考，合计最多 10 项 | [Muse video 2.0](#video-doubao-muse-video-20) |
| `tyw3-wan3.0-720p` / `tyw3-wan3.0-1080p` / `tyw3-wan3.0vip-720p` / `tyw3-wan3.0vip-1080p` | Wan3.0 | `720p` / `1080p` | 文本、图、视频、音频参考 | [unified](#video-doubao-unified) |
| `tyw3-wan3c-720p` | Wan3.0特价(次) | `720p` | 文本、图、视频、音频参考 | [unified](#video-doubao-unified) |
| `tyw3-wan3c2-480p` / `tyw3-wan3c2-720p` | Wan3.0速刷(次) | `480p` / `720p` | 文本、图、最多 1 段视频、音频参考 | [Wan3.0 速刷](#video-doubao-wan30-速刷) |
| `tyw3-wan4.0-480p` / `tyw3-wan4.0-720p` / `tyw3-wan4.0-1080p` | HappyWan（全参版） | `480p` / `720p` / `1080p` | 文本、图、视频、音频参考 | [unified](#video-doubao-happywan) |
| `tyw3a-wan4.0-720p` / `tyw3a-wan4.0-1080p` | HappyWan（图音版） | `720p` / `1080p` | 文本、图、音频参考 | [unified](#video-doubao-happywan) |
| `tyw3-wan4c-480p` / `tyw3-wan4c-720p` | HappyWan特价(次) | `480p` / `720p` | 文本、图、视频、音频参考 | [unified](#video-doubao-happywan) |
| `tyau-seed-audio-1.5` | Seed Audio 1.5 | 省略 | 按模式使用文本、视频和参考音频 | [五种音频模式](#video-doubao-模式与参数) |

<a name="video-generation-旧模型迁移"></a>

#### 旧模型迁移

- 可灵 4.5 旧按次 ID `ty25-kl4.5c-480p` 仅供历史任务识别。新请求按分辨率改用[可灵 4.5 按秒模型](#video-doubao-可灵-45-预览)。已受理任务继续用原任务 ID 查询。
- 原先使用 `ty25-seedanceflash-2.5-480p` 或 `ty-sd2fastc` 的集成，请按分辨率和参考素材要求从 [SD 模型表](#video-generation-模型与输入)选择替代 ID。`ty-sd2proc` 现用 `720p`。
- Magi-2 的 `ty-magi2c-720p` 和 `ty-magi2c-1080p` 用于识别历史任务。

<a name="video-generation-旧-s2-迁移"></a>

##### 旧 S2 迁移

全能视频 S2、S2 Fast 和 S2.5 转为兼容项，停止日常维护。已有集成应尽快改用现行路由。已受理任务继续用原任务 ID 查询。

| 旧 `model` | 建议迁移的 `model` | `resolution` |
| --- | --- | --- |
| `seedance-2.0-480p` | `ty-sdmini-2.0-office-480p` | `480p` |
| `seedance-2.0-720p` | `ty-sdmini-2.0-office-720p` | `720p` |
| `seedance-2.0-fast-480p` | `ty-sdfast-2.0-office-480p` | `480p` |
| `seedance-2.0-fast-720p` | `ty-sdfast-2.0-office-720p` | `720p` |
| `seedance-2.5-480p` | `ty25-sd-2.5-office-480p` | `480p` |
| `seedance-2.5-720p` | `ty25-sd-2.5-office-720p` | `720p` |

提交前按所选模型核对时长、比例及素材上限，将 `content` 中的参考素材改为各自的 URL 数组。[全能视频 SD 限制](#video-generation-全能视频-sd) · [字段迁移](#video-doubao-content)

<a name="video-generation-提交与查询"></a>

### 提交与查询

```text
POST /v1/videos
GET /v1/videos/{id}
```

1. 按 [请求体](#video-doubao) 提交 JSON。视频生成的素材使用公网 HTTP(S) 地址，Seed Audio 1.5 的素材使用公网 HTTPS 直链。
2. HTTP `200` / `202` 后，从根对象或 `data` 中读取 `id`、`task_id`、`video_id`、`taskId`、`videoId`，保存任务 ID。
3. 查询同一任务，按响应的 `Retry-After` 控制查询频率；查询超时或未知状态时保留 ID，以便后续重查。
4. 状态为成功且取得结果 URL 后再下载。失败时保留任务 ID 与错误信息。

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

Seed Audio 1.5 返回音轨，优先读取 `audio_url`。签名链接和兼容字段见[音频结果](#video-doubao-音频结果)。

`results` 为数组时保留全部有效 `results[*].url`。从最终 URL 下载产物，[ComfyUI 与 PSD](#comfyui) 按各自的媒体类型解析结果。

<a name="video-doubao"></a>

## 视频请求体

模型与任务查询见 [视频 API](#video-generation)，Base URL 与鉴权见 [接入准备](#quickstart)。以下请求体均提交到 `POST /v1/videos`。将示例 URL 替换为公网素材地址，Seed Audio 1.5 的素材须使用 HTTPS。

<a name="video-doubao-unified"></a>

### unified

视频生成请求包含 `model`、非空 `prompt`、整数秒 `duration`、比例字符串 `aspect_ratio` 和分辨率字符串 `resolution`。各模型的可选值见[模型表](#video-generation-模型与输入)。

| 可选字段 | 类型 |
| --- | --- |
| `reference_image_urls` | 图片 URL 字符串数组 |
| `reference_videos` | 视频 URL 字符串数组 |
| `reference_audios` | 音频 URL 字符串数组，O Flash1.2 省略 |
| `audio` | 控制生成声音的布尔值，MiniMax H3、H3V、可灵 4.5 和 Muse video 2.0 省略 |

参考数组只传公网 HTTP(S) URL，保持各类素材的原顺序。按模型表选择支持的素材，省略空数组。纯文生省略全部参考字段。

MiniMax H3 图音版 `ty-minimaxh3` 仍传 `resolution: "2K"`。H3V 全参版的 `tyh3-minimaxh3v-2k` 保留原 ID，`resolution` 从 `"2K"` 改为 `"1080p"`。`tyh3-minimaxh3v-768p` 仍传 `"768p"`。

O Flash1.2 的 4K 请求使用 `model: "tyom-gemini-omni-1.2-flash-4k"`、`resolution: "4K"`。Wan VIP 使用 `tyw3-wan3.0vip-720p` / `tyw3-wan3.0vip-1080p`，`resolution` 仍传 `"720p"` / `"1080p"`。

O Flash1.2 的 `duration` 为 3 至 15 的整数，`aspect_ratio` 为 `"16:9"` 或 `"9:16"`。H3V 有参考视频时，要求 `ceil(参考视频秒数) + duration ≤ 25`。H3V 的片段时长需在提交前取得，不随请求体发送。

<a name="video-doubao-全能视频-sd-示例"></a>

#### 全能视频 SD 示例

以下请求使用全能官 SD2.5 的 `720p` 路由，提交图、视频和音频参考。SD 特价使用相同的字段，按选定 ID 和素材限制配对分辨率。[官方 SD 与特价模型表](#video-generation-模型与输入)

```json
{
  "model": "ty25-sd-2.5-office-720p",
  "prompt": "保持参考图中的产品，参考视频运镜与音频生成广告片。",
  "duration": 10,
  "aspect_ratio": "9:16",
  "resolution": "720p",
  "reference_image_urls": ["https://example.com/product.png"],
  "reference_videos": ["https://example.com/motion.mp4"],
  "reference_audios": ["https://example.com/sound.mp3"],
  "audio": true
}
```

<a name="video-doubao-o-flash12-示例"></a>

#### O Flash1.2 示例

使用 `reference_videos` 指定视频，`audio` 控制生成声音。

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

<a name="video-doubao-wan30-速刷"></a>

#### Wan3.0 速刷

两档参考单价均为 90 积分/次。`tyw3-wan3c2-480p` 支持 4–22 秒，`tyw3-wan3c2-720p` 支持 4–10 秒。每次最多 10 张图、1 段视频、5 段音频，合计 16 项。参考视频和音频单段均为 2–15 秒，两类素材各自累计最多 15 秒。

```json
{
  "model": "tyw3-wan3c2-480p",
  "prompt": "让镜头沿着参考视频的运镜缓慢靠近展台。",
  "duration": 15,
  "aspect_ratio": "16:9",
  "resolution": "480p",
  "reference_videos": ["https://example.com/motion.mp4"],
  "audio": true
}
```

<a name="video-doubao-可灵-45-预览"></a>

#### 可灵 4.5 预览

`ty25-kl4.5-480p` 和 `ty25-kl4.5-1080p` 均支持 4–45 秒，参考单价分别为 15 和 30 积分/输出秒。

用 `aspect_ratio` 指定视频画幅。`reference_image_urls` 最多传 9 张参考图，每张图对应一个 URL。提示词中的 `[@1]`、`[@2]` 按数组顺序指代图片。纯文生省略图片数组。两档都省略 `audio`、`reference_videos` 和 `reference_audios`。

```json
{
  "model": "ty25-kl4.5-1080p",
  "prompt": "将 [@1] 中的咖啡杯放在 [@2] 的木桌上，镜头缓慢推近。",
  "duration": 10,
  "aspect_ratio": "16:9",
  "resolution": "1080p",
  "reference_image_urls": ["https://example.com/cup.jpg", "https://example.com/table.jpg"]
}
```

<a name="video-doubao-muse-video-20"></a>

#### Muse video 2.0

两条路由均传 `resolution: "720p"`，`aspect_ratio` 可选 `16:9`、`9:16`、`1:1`、`4:3` 或 `3:4`。可传音频参考 `reference_audios`，省略生成声音的开关 `audio`。

| `model` | 输出时长 | 参考单价 |
| --- | --- | --- |
| `tymu-muse2-video-720p` | 4–60 秒 | 10.8 积分/输出秒 |
| `tymu-muse2c-video-720p` | 4–30 秒 | 120 积分/次 |

每次最多 10 张图、5 段视频、5 段音频，三类合计最多 10 项。例如传入 1 段视频和 1 段音频后，还能传 8 张图。每段时长须大于 0，视频累计最多 60 秒，音频累计最多 30 秒，分别计算，与输出时长无关。

```json
{
  "model": "tymu-muse2c-video-720p",
  "prompt": "保持参考图里的杯身纹理，沿用参考视频的运镜和音频的节奏。",
  "duration": 15,
  "aspect_ratio": "3:4",
  "resolution": "720p",
  "reference_image_urls": ["https://example.com/cup.jpg"],
  "reference_videos": ["https://example.com/motion.mp4"],
  "reference_audios": ["https://example.com/sound.mp3"]
}
```

<a name="video-doubao-happywan"></a>

#### HappyWan

三个版本都用 `unified` 格式。特价 `480p` 支持 4–40 秒，其他档位支持 5–45 秒。按 `resolution` 选择完整请求 ID。[模型表](#video-generation-其他视频与音频模型)

| 版本 | 分辨率 | 图片 | 视频 | 音频 | 合计 | 计费单位 |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| 全参版 | `480p`、`720p`、`1080p` | 50 | 10 | 10 | 70 | 输出秒数 |
| 图音版 | `720p`、`1080p` | 50 | 0 | 10 | 60 | 输出秒数 |
| 特价版 | `480p`、`720p` | 50 | 10 | 10 | 70 | 次 |

参考视频每段 2 至 30 秒，共计最多 30 秒。全参按秒版的参考视频总长还需在 `duration + 0.5` 秒以内。参考音频每段 2 至 45 秒，共计最多 45 秒。两类素材分别累计，请求只传素材 URL。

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

<a name="video-doubao-content"></a>

### content

`content` 是旧 S2 的兼容格式。迁移时按表替换 `model`、补上 `resolution`，再按下表改写提交字段。[旧 S2 模型迁移表](#video-generation-旧-s2-迁移)

| 旧字段 | 新请求字段 |
| --- | --- |
| `prompt` 或 `content` 中的 `text` 项 | `prompt` |
| `ratio` | `aspect_ratio` |
| `generate_audio` | `audio` |
| `content` 图片项的 `image_url.url` | `reference_image_urls` |
| `content` 视频项的 `video_url.url` | `reference_videos` |
| `content` 音频项的 `audio_url.url` | `reference_audios` |

各参考数组保持原顺序，省略空数组和旧 `content`。`duration` 仍填整数秒，以所选模型的时长范围为准。[全能视频 SD 请求示例](#video-doubao-全能视频-sd-示例)

官方 SD 和现行可灵 4.5 路由都把图片作为普通参考。旧请求依赖 `first_frame` 或 `last_frame` 时，需要单独确认目标模型支持首尾帧控制，不能直接按图片顺序迁移。

<a name="video-doubao-视频配音"></a>

### 视频配音

Seed Audio 1.5 的五种功能共用 `tyau-seed-audio-1.5`，通过 `mode` 选择。任务完成后返回一条合成音轨。需要带配音的视频时，将该音轨与原视频合并。

<a name="video-doubao-模式与参数"></a>

#### 模式与参数

`model` 和非空字符串 `prompt` 必填。提交时显式传入 `mode`，省略时默认为 `music`。没有可用素材时，可直接用[作曲示例](#video-doubao-作曲)联调。

| 功能与示例 | `mode` | `reference_videos` | `reference_audios` | `duration` |
| --- | --- | --- | --- | --- |
| [视频配音](#video-doubao-双人视频配音) | `voice_video` | 1 段 | 1 至 5 段 | 省略，跟随视频 |
| [翻译配音](#video-doubao-翻译配音) | `voice_translation` | 1 段，含原始对白 | 省略 | 省略，跟随视频 |
| [文本配音](#video-doubao-文本配音) | `voice_text` | 省略 | 1 至 5 段 | 2 至 120 秒，默认 120 秒 |
| [视频音效](#video-doubao-视频音效) | `sound_fx` | 1 段 | 1 至 5 段 | 省略，跟随视频 |
| [作曲](#video-doubao-作曲) | `music` | 省略 | 省略 | 2 至 180 秒，默认 180 秒 |

素材使用生成期间可匿名读取的公网 HTTPS 直链。`reference_videos` 和 `reference_audios` 都是 URL 字符串数组，单个素材也用数组。兼容字段如下，同时传入同类字段时优先读取表中第一列。

| 首选数组 | 兼容数组 | 兼容单值 |
| --- | --- | --- |
| `reference_videos` | `reference_video_urls` | `reference_video_url` |
| `reference_audios` | `reference_audio_urls` | `reference_audio_url` |

有视频时，`@1` 引用视频，`@2` 起按数组顺序引用参考音频。没有视频时，从 `@1` 开始引用第一段参考音频。提交时保留数字编号，服务端会展开为 `@Video1`、`@Audio1` 等。`prompt` 按展开后的文本计数，最多 9,400 个 Unicode 字符。

文本配音和作曲使用整数 `duration` 指定目标秒数，也可使用兼容字段 `seconds`，如 `"seconds": "10"`。两者只传一个，实际时长以解码结果为准。跟随视频的模式直接省略这两个字段。仅翻译配音可传 `target_language`。省略 `size`、`resolution`、`aspect_ratio`、`audio`、图片字段和未使用的空字段。

<a name="video-doubao-双人视频配音"></a>

#### 双人视频配音

准备一段 4 至 120 秒的视频，可静音或带原声。为两个角色各准备一段参考音频，每段 2 至 30 秒。以下以 16 秒视频为例，把地址换成真实素材，再将请求体保存为 UTF-8 编码的 `request.json`。

```json
{
  "model": "tyau-seed-audio-1.5",
  "mode": "voice_video",
  "prompt": "给@1做普通话双人对白配音。左侧红衣女生用@2的音色，右侧蓝衣男生用@3的音色。只说引号内的台词，按画面开口顺序说话，语气自然，不加旁白、音乐或额外台词。\n[0.4-3.5s] 左侧红衣女生说：“外面下雨了，伞在哪里？”\n[4.4-7.5s] 右侧蓝衣男生说：“就在门口，蓝色的那把。”\n[8.4-11.5s] 左侧红衣女生说：“两张车票你都带了吗？”\n[12.4-15.5s] 右侧蓝衣男生说：“带了，我们三点出发。”",
  "reference_videos": ["https://example.com/silent.mp4"],
  "reference_audios": ["https://example.com/A.wav", "https://example.com/B.wav"]
}
```

| 提示词引用 | 请求字段 | 用途 |
| --- | --- | --- |
| `@1` | `reference_videos[0]` | 原视频 |
| `@2` | `reference_audios[0]` | 左侧红衣女生的音色 |
| `@3` | `reference_audios[1]` | 右侧蓝衣男生的音色 |

- 只附实际用到的音频，在提示词里说明各自用途。删除或调换音频后按最终顺序重排引用编号。
- 同一角色用同一称呼。每句写明起止秒数、说话人和台词。时间标记用于引导开口，快速对白可能偏晚。
- 长片可按场景拆分。人物持续开口时，模型可能在留白处补出对白。

<a name="video-doubao-提交与查询"></a>

#### 提交与查询

按[接入入口](#quickstart-鉴权与-base-url)设置 `MAIN_BASE` 和 `XINBAO_API_KEY`。创建和查询使用同一地址与密钥。

```bash
curl -sS -i "$MAIN_BASE/v1/videos" \
  -H "Authorization: Bearer $XINBAO_API_KEY" \
  -H "Content-Type: application/json" \
  --data-binary @request.json
```

创建成功后立即保存 `id`。同一响应中的 `task_id` 与 `id` 相同。

```json
{
  "id": "task_example",
  "task_id": "task_example",
  "object": "video",
  "status": "queued",
  "progress": 0
}
```

用原任务 ID 查询，建议每 5 秒查一次。查询中断后继续使用同一 ID。

```bash
TASK_ID='task_example'
curl -sS -i "$MAIN_BASE/v1/videos/$TASK_ID" \
  -H "Authorization: Bearer $XINBAO_API_KEY"
```

根据 `status` 判断是否继续查询。任务失败时 `progress` 也可能为 100。

| `status` | 处理方式 |
| --- | --- |
| `queued` | 任务排队中，继续查询。 |
| `in_progress` | 任务生成中，继续查询。 |
| `completed` | 取得有效音频链接后停止轮询。链接缺失时保留 ID 并重新查询。 |
| `failed` | 停止轮询，读取 `error.message` 和 `error.code`。 |
| `unknown` | 保留任务 ID，稍后再查。 |

<a name="video-doubao-音频结果"></a>

#### 音频结果

完成响应示例中的四个顶层地址字段都指向同一份音频。

```json
{
  "id": "task_example",
  "task_id": "task_example",
  "object": "video",
  "status": "completed",
  "progress": 100,
  "audio_url": "https://example.com/result.mp3?exp=EXPIRES&sig=SIGNATURE",
  "url": "https://example.com/result.mp3?exp=EXPIRES&sig=SIGNATURE",
  "video_url": "https://example.com/result.mp3?exp=EXPIRES&sig=SIGNATURE",
  "result_url": "https://example.com/result.mp3?exp=EXPIRES&sig=SIGNATURE",
  "metadata": {
    "media_type": "audio",
    "url": "https://example.com/result.mp3?exp=EXPIRES&sig=SIGNATURE"
  }
}
```

1. 优先读取 `audio_url`。可回退到 `url`、`video_url`、`result_url` 或 `metadata.url`。即使 `object` 为 `video`，只要 `metadata.media_type` 为 `audio`，结果就是音频。
2. 将完整签名链接保存为 `AUDIO_URL`，保留查询参数和原始编码。在链接到期前直接下载，无需追加 `/content` 或携带 API 密钥。
3. 按文件实际格式解码，时长以解码结果为准。翻译配音的地址即使以 `.mp3` 结尾，也可能返回 WAV。

```bash
curl -fsSL "$AUDIO_URL" -o result.audio
```

<a name="video-doubao-错误与重试"></a>

#### 错误与重试

先检查 HTTP 状态，再处理任务状态。JSON 错误可读顶层 `message` 和 `code`，也兼容 `error.message` 和 `error.code`。网关错误可能返回非 JSON 响应。

| 场景 | 处理方式 |
| --- | --- |
| 创建返回 `400` 或 `422`，明确为参数错误 | 核对模式、素材数量、编号和时长，修正后提交。 |
| 创建时断连、超时，或收到 `502`、`504`、`524`，且没有 ID | 保存提交时间和错误信息。核对任务记录后再决定是否重提，避免重复生成和扣费。 |
| 已取得 ID，查询时断连、超时或遇到临时服务器错误 | 逐步延长查询间隔，只重试该 ID 的 GET 请求。 |
| 收到 `401` 或 `403` | 核对令牌和模型访问权限。有 ID 时恢复权限后继续查询。 |
| 任务进入 `failed` | 停止轮询，保留错误信息和任务 ID 供排查。 |

<a name="video-doubao-其他请求示例"></a>

#### 其他请求示例

以下请求体可替换 `request.json`，共用上述提交、查询和下载步骤。

<a name="video-doubao-单人视频配音"></a>

##### 单人视频配音

```json
{
  "model": "tyau-seed-audio-1.5",
  "mode": "voice_video",
  "prompt": "为@1制作一段清晰自然的旁白，参考@2的音色念出：“流动的色彩，点亮新的一天。”",
  "reference_videos": ["https://example.com/clip.mp4"],
  "reference_audios": ["https://example.com/voice.mp3"]
}
```

<a name="video-doubao-翻译配音"></a>

##### 翻译配音

原视频需有清晰对白，建议时长 4 至 120 秒，宽和高各 300 至 6000 像素。`target_language` 默认为 `en`，语言代码区分大小写。

`ar`、`zh`、`cs`、`da`、`nl`、`en`、`fil`、`fi`、`fr`、`de`、`el`、`hi`、`hu`、`id`、`it`、`ja`、`ko`、`ms`、`no`、`pl`、`pt-BR`、`pt-PT`、`ro`、`ru`、`es-MX`、`es-ES`、`sv`、`th`、`tr`、`vi` 均可用。

```json
{
  "model": "tyau-seed-audio-1.5",
  "mode": "voice_translation",
  "prompt": "把@1的英语旁白翻译成简体中文并用中文配音，保持原来节奏。",
  "reference_videos": ["https://example.com/clip.mp4"],
  "target_language": "zh"
}
```

<a name="video-doubao-文本配音"></a>

##### 文本配音

```json
{
  "model": "tyau-seed-audio-1.5",
  "mode": "voice_text",
  "prompt": "参考@1的音色，用轻松自然的普通话说：“早安，今天的阳光刚刚好，一起去散步吧。”",
  "reference_audios": ["https://example.com/voice.mp3"],
  "duration": 6
}
```

<a name="video-doubao-视频音效"></a>

##### 视频音效

在提示词里写明每段参考音频的声音，以及它对应的画面动作。

```json
{
  "model": "tyau-seed-audio-1.5",
  "mode": "sound_fx",
  "prompt": "给@1制作音效。以@2的脚步声为音源，在画面中每次落脚时播放，脚步远去时逐渐减弱。",
  "reference_videos": ["https://example.com/clip.mp4"],
  "reference_audios": ["https://example.com/footsteps.wav"]
}
```

<a name="video-doubao-作曲"></a>

##### 作曲

```json
{
  "model": "tyau-seed-audio-1.5",
  "mode": "music",
  "prompt": "原创十秒音乐片头。轻快温暖的原声钢琴与木琴，节奏清晰，先由钢琴起句，木琴应答，最后一个和弦自然收尾。纯器乐。",
  "duration": 10
}
```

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

创建后保存根字段 `id`。即使创建响应的状态缺失或未知，也用该 ID 查询。若只有嵌套 ID 或上游任务号，受理结果仍不确定，先核对远端任务再决定是否重发。

查询时以根字段 `status` 为准。`queued` 为排队、`in_progress` 为运行中、`completed` 为成功、`failed` 为失败。未知状态时保留 ID 并报告异常，等确认成功后再下载。

成功后依次从 `url`、`video_url`、`result_url`、`metadata.meitu.psd_url` 取得 PSD 下载地址。`metadata.meitu.project_json` 是独立的项目数据，按原结构保留；`video_url` 在此模型中仍指向 PSD 产物。
