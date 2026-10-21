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

用于模型表中的 `ty25-*`、`ty-sd2proc`、`ty-minimaxh3`、`tyh3-*`、`tyw3-*`。核心字段为 `model`、非空 `prompt`、整数秒 `duration`、比例字符串 `aspect_ratio`、分辨率字符串 `resolution`。

| 可选字段 | 类型 |
| --- | --- |
| `reference_image_urls` | 图片 URL 字符串数组 |
| `reference_videos` | 视频 URL 字符串数组 |
| `reference_audios` | 音频 URL 字符串数组 |
| `audio` | 布尔值；`ty-minimaxh3`、`tyh3-*` 省略 |

空素材数组省略；纯文生省略全部参考字段。`ty25-sd25proc-720p` 使用含 `reference_image_urls` 的图参考请求体。`ty-minimaxh3` 的 `resolution` 为 `"2K"`；`tyh3-minimaxh3v-2k` 也传 `"2K"`。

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

## omni

| API `model` | 输入字段 |
| --- | --- |
| `omni_flash` | 仅文本，省略素材字段 |
| `omni_flash_components` | `images`：图片 URL 字符串数组 |
| `omni_flash_edit` | `input_video`：视频 URL 字符串；可附 `images` |

共同字段为 `prompt`、`aspect_ratio`、`seconds`。`aspect_ratio` 使用 `"16:9"` / `"9:16"`；`seconds` 为字符串 `"4"` / `"6"` / `"8"` / `"10"`。请求只发送这些字段和相应素材字段。

```json
{
  "model": "omni_flash_edit",
  "prompt": "保留主体动作，将场景调整为温暖的黄昏。",
  "aspect_ratio": "9:16",
  "seconds": "8",
  "input_video": "https://example.com/input.mp4"
}
```
