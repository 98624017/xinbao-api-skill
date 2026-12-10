# 视频请求体

模型与任务查询见 [视频 API](video-generation.md)，Base URL 与鉴权见 [接入准备](quickstart.md)。以下 JSON 均提交到 `POST /v1/videos`；将示例 URL 替换为实际公网 HTTP(S) 素材地址。

## content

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

## unified

本节适用于模型表中标为 unified 的路由。核心字段为 `model`、非空 `prompt`、整数秒 `duration`、比例字符串 `aspect_ratio`、分辨率字符串 `resolution`。[模型表](video-generation.md)

| 可选字段 | 类型 |
| --- | --- |
| `reference_image_urls` | 图片 URL 字符串数组 |
| `reference_videos` | 视频 URL 字符串数组 |
| `reference_audios` | 音频 URL 字符串数组；O Flash1.2 省略 |
| `audio` | 控制生成声音的布尔值；`ty-minimaxh3`、`tyh3-*` 省略 |

空素材数组省略；纯文生省略全部参考字段。各类素材是否支持按模型表选择。`ty25-sd25proc-720p` 使用含 `reference_image_urls` 的图参考请求体。

分辨率与请求 ID 对应，保留枚举大小写：H3 / H3V 的高分辨率为 `"2K"`，O Flash1.2 的 4K 请求为 `model: "tyom-gemini-omni-1.2-flash-4k"`、`resolution: "4K"`。Wan VIP 使用 `tyw3-wan3.0vip-720p` / `tyw3-wan3.0vip-1080p`，`resolution` 仍传 `"720p"` / `"1080p"`。

以下为参考项目采用的请求条件：O Flash1.2 的 `duration` 为 3–15 的整数，`aspect_ratio` 为 `"16:9"` / `"9:16"`；Magi-2 的 `duration` 为 5–30 的整数；H3V 有参考视频时，要求 `ceil(参考视频秒数) + duration ≤ 25`。H3V 的片段时长需在提交前取得，不随请求体发送。

按参考客户端的提交限制，SD2.5flash 特价和 SD2.5pro 特价各路由支持生成 5–30 秒，最多输入 10 张图、5 段视频、5 段音频，合计 20 项。

按客户端校验，HappyWan 支持生成 5–45 秒，每次最多输入 50 张图、10 段视频、10 段音频，合计 70 项。参考视频每段 2–30 秒，共计最多 30 秒。参考音频每段 2–45 秒，共计最多 45 秒。两类素材分别累计，请求体中只传素材 URL。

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

下面的 HappyWan 请求同时使用图片、视频和音频参考。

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
