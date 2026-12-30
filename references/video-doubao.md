# 视频请求体

模型与任务查询见 [视频 API](video-generation.md)，Base URL 与鉴权见 [接入准备](quickstart.md)。以下请求体均提交到 `POST /v1/videos`。将示例 URL 替换为公网素材地址，Seed Audio 1.5 的素材须使用 HTTPS。

## unified

视频生成请求包含 `model`、非空 `prompt`、整数秒 `duration`、比例字符串 `aspect_ratio` 和分辨率字符串 `resolution`。各模型的可选值见[模型表](video-generation.md#模型与输入)。

| 可选字段 | 类型 |
| --- | --- |
| `reference_image_urls` | 图片 URL 字符串数组 |
| `reference_videos` | 视频 URL 字符串数组 |
| `reference_audios` | 音频 URL 字符串数组，O Flash1.2 省略 |
| `audio` | 控制生成声音的布尔值，MiniMax H3、H3V、可灵 4.5 和 Muse video 2.0 省略 |

参考数组只传公网 HTTP(S) URL，保持各类素材的原顺序。按模型表选择支持的素材，省略空数组。纯文生省略全部参考字段。

MiniMax H3 图音版 `ty-minimaxh3` 传 `resolution: "2K"`。H3V 全参版的 `tyh3-minimaxh3v-2k` 传 `"1080p"`，`tyh3-minimaxh3v-768p` 传 `"768p"`。

O Flash1.2 的 4K 请求使用 `model: "tyom-gemini-omni-1.2-flash-4k"`、`resolution: "4K"`。Wan VIP 使用 `tyw3-wan3.0vip-720p` / `tyw3-wan3.0vip-1080p`，`resolution` 分别传 `"720p"` / `"1080p"`。

O Flash1.2 的 `duration` 为 3 至 15 的整数，`aspect_ratio` 为 `"16:9"` 或 `"9:16"`。H3V 有参考视频时，要求 `ceil(参考视频秒数) + duration ≤ 25`。H3V 的片段时长需在提交前取得，不随请求体发送。

### 全能视频 SD 示例

以下请求使用全能官 SD2.5 的 `720p` 路由，提交图、视频和音频参考。SD 特价使用相同的字段，按选定 ID 和素材限制配对分辨率。[官方 SD 与特价模型表](video-generation.md#模型与输入)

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

### O Flash1.2 示例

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

### Wan3.0 速刷

`tyw3-wan3c2-480p` 支持 4–22 秒，`tyw3-wan3c2-720p` 支持 4–10 秒。每次最多 10 张图、1 段视频、5 段音频，合计 16 项。参考视频和音频单段均为 2–15 秒，两类素材各自累计最多 15 秒。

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

### 可灵 4.5 预览

`ty25-kl4.5-480p` 和 `ty25-kl4.5-1080p` 均支持 4–45 秒。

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

### Muse video 2.0

两条路由均传 `resolution: "720p"`，`aspect_ratio` 可选 `16:9`、`9:16`、`1:1`、`4:3` 或 `3:4`。可传音频参考 `reference_audios`，省略生成声音的开关 `audio`。

| `model` | 输出时长 |
| --- | --- |
| `tymu-muse2-video-720p` | 4–60 秒 |
| `tymu-muse2c-video-720p` | 4–30 秒 |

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

### Magi-2.5

`ty25-magi-2.5c-1080p` 仅支持 `resolution: "1080p"`。`duration` 填 5–30 的整数，单位为秒。`aspect_ratio` 可选 `21:9`、`16:9`、`4:3`、`1:1`、`3:4` 或 `9:16`。用布尔值 `audio` 控制是否生成声音。

每次最多传 50 张图片、10 段视频和 10 段音频，合计最多 70 项。视频和音频每段均为 2–30 秒，两类素材分别累计，各自最多 30 秒。例如生成 5 秒视频时，也可以同时传入 30 秒参考视频和 30 秒参考音频。

```json
{
  "model": "ty25-magi-2.5c-1080p",
  "prompt": "保留参考图中咖啡壶的外观，沿用参考视频的运镜，按参考音频的节奏展示冲煮过程。",
  "duration": 10,
  "aspect_ratio": "16:9",
  "resolution": "1080p",
  "reference_image_urls": ["https://example.com/pot.jpg"],
  "reference_videos": ["https://example.com/motion.mp4"],
  "reference_audios": ["https://example.com/sound.mp3"],
  "audio": true
}
```

### HappyWan

三个版本都用 `unified` 格式。特价 `480p` 支持 4–40 秒，其他档位支持 5–45 秒。按 `resolution` 选择完整请求 ID。[模型表](video-generation.md#其他视频与音频模型)

| 版本 | 分辨率 | 图片 | 视频 | 音频 | 合计 |
| --- | --- | ---: | ---: | ---: | ---: |
| 全参版 | `480p`、`720p`、`1080p` | 50 | 10 | 10 | 70 |
| 图音版 | `720p`、`1080p` | 50 | 0 | 10 | 60 |
| 特价版 | `480p`、`720p` | 50 | 10 | 10 | 70 |

参考视频每段 2 至 30 秒，共计最多 30 秒。全参版的参考视频总长还需在 `duration + 0.5` 秒以内。参考音频每段 2 至 45 秒，共计最多 45 秒。两类素材分别累计，请求只传素材 URL。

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

## content

`content` 是旧 S2 的兼容格式。迁移时按表替换 `model`、补上 `resolution`，再按下表改写提交字段。[旧 S2 模型迁移表](video-generation.md#旧-s2-迁移)

| 旧字段 | 新请求字段 |
| --- | --- |
| `prompt` 或 `content` 中的 `text` 项 | `prompt` |
| `ratio` | `aspect_ratio` |
| `generate_audio` | `audio` |
| `content` 图片项的 `image_url.url` | `reference_image_urls` |
| `content` 视频项的 `video_url.url` | `reference_videos` |
| `content` 音频项的 `audio_url.url` | `reference_audios` |

各参考数组保持原顺序，省略空数组和旧 `content`。`duration` 仍填整数秒，以所选模型的时长范围为准。[全能视频 SD 请求示例](#全能视频-sd-示例)

官方 SD 和现行可灵 4.5 路由都把图片作为普通参考。旧请求依赖 `first_frame` 或 `last_frame` 时，需要单独确认目标模型支持首尾帧控制，不能直接按图片顺序迁移。

## 视频配音

Seed Audio 1.5 的五种功能共用 `tyau-seed-audio-1.5`，通过 `mode` 选择。任务完成后返回一条合成音轨。需要带配音的视频时，将该音轨与原视频合并。

### 模式与参数

`model` 和非空字符串 `prompt` 必填。提交时显式传入 `mode`，省略时默认为 `music`。没有可用素材时，可直接用[作曲示例](#作曲)联调。

| 功能与示例 | `mode` | `reference_videos` | `reference_audios` | `duration` |
| --- | --- | --- | --- | --- |
| [视频配音](#双人视频配音) | `voice_video` | 1 段 | 1 至 5 段 | 省略，跟随视频 |
| [翻译配音](#翻译配音) | `voice_translation` | 1 段，含原始对白 | 省略 | 省略，跟随视频 |
| [文本配音](#文本配音) | `voice_text` | 省略 | 1 至 5 段 | 2 至 120 秒，默认 120 秒 |
| [视频音效](#视频音效) | `sound_fx` | 1 段 | 1 至 5 段 | 省略，跟随视频 |
| [作曲](#作曲) | `music` | 省略 | 省略 | 2 至 180 秒，默认 180 秒 |

素材使用生成期间可匿名读取的公网 HTTPS 直链。`reference_videos` 和 `reference_audios` 都是 URL 字符串数组，单个素材也用数组。兼容字段如下，同时传入同类字段时优先读取表中第一列。

| 首选数组 | 兼容数组 | 兼容单值 |
| --- | --- | --- |
| `reference_videos` | `reference_video_urls` | `reference_video_url` |
| `reference_audios` | `reference_audio_urls` | `reference_audio_url` |

有视频时，`@1` 引用视频，`@2` 起按数组顺序引用参考音频。没有视频时，从 `@1` 开始引用第一段参考音频。提交时保留数字编号，服务端会展开为 `@Video1`、`@Audio1` 等。`prompt` 按展开后的文本计数，最多 9,400 个 Unicode 字符。

文本配音和作曲使用整数 `duration` 指定目标秒数，也可使用兼容字段 `seconds`，如 `"seconds": "10"`。两者只传一个，实际时长以解码结果为准。跟随视频的模式直接省略这两个字段。仅翻译配音可传 `target_language`。省略 `size`、`resolution`、`aspect_ratio`、`audio`、图片字段和未使用的空字段。

### 双人视频配音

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

### 提交与查询

按[接入入口](quickstart.md#鉴权与-base-url)设置 `MAIN_BASE` 和 `XINBAO_API_KEY`。创建和查询使用同一地址与密钥。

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

### 音频结果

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

### 错误与重试

先检查 HTTP 状态，再处理任务状态。JSON 错误可读顶层 `message` 和 `code`，也兼容 `error.message` 和 `error.code`。网关错误可能返回非 JSON 响应。

| 场景 | 处理方式 |
| --- | --- |
| 创建返回 `400` 或 `422`，明确为参数错误 | 核对模式、素材数量、编号和时长，修正后提交。 |
| 创建时断连、超时，或收到 `502`、`504`、`524`，且没有 ID | 保存提交时间和错误信息。核对任务记录后再决定是否重提，避免重复创建任务。 |
| 已取得 ID，查询时断连、超时或遇到临时服务器错误 | 逐步延长查询间隔，只重试该 ID 的 GET 请求。 |
| 收到 `401` 或 `403` | 核对令牌和模型访问权限。有 ID 时恢复权限后继续查询。 |
| 任务进入 `failed` | 停止轮询，保留错误信息和任务 ID 供排查。 |

### 其他请求示例

以下请求体可替换 `request.json`，共用上述提交、查询和下载步骤。

#### 单人视频配音

```json
{
  "model": "tyau-seed-audio-1.5",
  "mode": "voice_video",
  "prompt": "为@1制作一段清晰自然的旁白，参考@2的音色念出：“流动的色彩，点亮新的一天。”",
  "reference_videos": ["https://example.com/clip.mp4"],
  "reference_audios": ["https://example.com/voice.mp3"]
}
```

#### 翻译配音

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

#### 文本配音

```json
{
  "model": "tyau-seed-audio-1.5",
  "mode": "voice_text",
  "prompt": "参考@1的音色，用轻松自然的普通话说：“早安，今天的阳光刚刚好，一起去散步吧。”",
  "reference_audios": ["https://example.com/voice.mp3"],
  "duration": 6
}
```

#### 视频音效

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

#### 作曲

```json
{
  "model": "tyau-seed-audio-1.5",
  "mode": "music",
  "prompt": "原创十秒音乐片头。轻快温暖的原声钢琴与木琴，节奏清晰，先由钢琴起句，木琴应答，最后一个和弦自然收尾。纯器乐。",
  "duration": 10
}
```
