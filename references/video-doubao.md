# 视频请求体

模型与任务查询见 [视频 API](video-generation.md)，Base URL 与鉴权见 [接入准备](quickstart.md)。以下 JSON 均提交到 `POST /v1/videos`。将示例 URL 替换为公网素材地址，配音素材必须使用 HTTPS。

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

### HappyWan

三个版本都用 `unified` 格式，生成时长为 5 至 45 秒。按[模型表](video-generation.md#模型与输入)选择与 `resolution` 对应的完整 ID。下表列出每次提交的参考素材上限。

| 版本 | 分辨率 | 图片 | 视频 | 音频 | 合计 | 计费单位 |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| 全参版 | `480p`、`720p`、`1080p` | 50 | 10 | 10 | 70 | 输出秒数 |
| 图音版 | `720p`、`1080p` | 50 | 0 | 10 | 60 | 输出秒数 |
| 特价版 | `480p`、`720p` | 50 | 10 | 10 | 70 | 次 |

参考视频每段 2 至 30 秒，共计最多 30 秒。参考音频每段 2 至 45 秒，共计最多 45 秒。两类素材分别累计，请求体只传素材 URL。

#### HappyWan 全参版与特价版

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

#### HappyWan 图音版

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

## 视频配音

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

用 `GET /v1/videos/{id}` 查询。任务成功后按[状态与结果](video-generation.md#状态与结果)读取视频地址或单独的 `audio_url`。
