# 视频 API

Base URL 与鉴权见 [接入准备](quickstart.md)。前端别名用于查找对应模型，以下 `model` 均为请求体中的实际值。

## 模型与输入

| API `model` | 前端别名 | 分辨率 | 输入能力 | 请求格式 |
| --- | --- | --- | --- | --- |
| `seedance-2.0-480p` / `seedance-2.0-720p` | 全能视频S2 | `480p` / `720p` | 文本、图、视频、音频参考；首尾帧 | [content](video-doubao.md#content) |
| `seedance-2.0-fast-480p` / `seedance-2.0-fast-720p` | 全能视频S2 Fast | `480p` / `720p` | 文本、图、视频、音频参考；首尾帧 | [content](video-doubao.md#content) |
| `seedance-2.5-480p` / `seedance-2.5-720p` | 全能视频S2.5 | `480p` / `720p` | 文本、图、视频、音频参考；首尾帧 | [content](video-doubao.md#content) |
| `ty25-seedanceflash-2.5-480p` / `ty25-seedanceflash-2.5-720p` | SD2.5flash特价 | `480p` / `720p` | 文本、图、视频、音频参考 | [unified](video-doubao.md#unified) |
| `ty25-seedance-2.5-480p` / `ty25-seedance-2.5-720p` / `ty25-seedance-2.5-1080p` | SD2.5pro特价 | `480p` / `720p` / `1080p` | 文本、图、视频、音频参考 | [unified](video-doubao.md#unified) |
| `ty25-sd25proc-720p` | SD2.5pro特价(次) | `720p` | 图、视频、音频参考；使用图参考请求体 | [unified](video-doubao.md#unified) |
| `ty-sd2fastc` | SD2.0fast特价(次) | `480p` / `720p` | 文本、图、视频、音频参考 | [unified](video-doubao.md#unified) |
| `ty-sd2proc` | SD2.0pro特价(次) | `480p` / `720p` | 文本、图、视频、音频参考 | [unified](video-doubao.md#unified) |
| `tyom-gemini-omni-1.2-flash-720p` / `tyom-gemini-omni-1.2-flash-1080p` / `tyom-gemini-omni-1.2-flash-4k` | O Flash1.2(次) | `720p` / `1080p` / `4K` | 文本、图、视频参考 | [unified](video-doubao.md#unified) |
| `ty-magi2c-720p` / `ty-magi2c-1080p` | Magi-2(次) | `720p` / `1080p` | 文本、图、视频、音频参考 | [unified](video-doubao.md#unified) |
| `ty-minimaxh3` | MiniMax H3(次) | `2K` | 文本、图、音频参考 | [unified](video-doubao.md#unified) |
| `tyh3-minimaxh3v-768p` / `tyh3-minimaxh3v-2k` | MiniMax H3V Pro(次) | `768p` / `2K` | 文本、图、视频、音频参考 | [unified](video-doubao.md#unified) |
| `tyw3-wan3.0-720p` / `tyw3-wan3.0-1080p` / `tyw3-wan3.0vip-720p` / `tyw3-wan3.0vip-1080p` | Wan3.0 | `720p` / `1080p` | 文本、图、视频、音频参考 | [unified](video-doubao.md#unified) |
| `tyw3-wan4.0-480p` / `tyw3-wan4.0-720p` / `tyw3-wan4.0-1080p` | HappyWan(Wan4.0) | `480p` / `720p` / `1080p` | 文本、图、视频、音频参考 | [unified](video-doubao.md#unified) |
| `tyw3-wan3c-720p` | Wan3.0特价(次) | `720p` | 文本、图、视频、音频参考 | [unified](video-doubao.md#unified) |

`content` 族将分辨率写进 `model`；`unified` 族同时传对应的 `resolution`。`ty-sd2proc`、`ty-sd2fastc` 仅靠该字段区分分辨率；Wan VIP 也传物理分辨率 `720p` / `1080p`。

两种格式均使用整数秒 `duration`；各模型的声音开关与特殊请求条件见 [unified](video-doubao.md#unified)。

比例使用 `ratio`（content）或 `aspect_ratio`（unified）：

- 常用值：`21:9`、`16:9`、`4:3`、`1:1`、`3:4`、`9:16`。
- `ty25-sd25proc-720p` 与 O Flash1.2 使用 `16:9` / `9:16`。
- Wan 使用 `16:9`、`4:3`、`1:1`、`3:4`、`9:16`。

## 提交与查询

```text
POST /v1/videos
GET /v1/videos/{id}
```

1. 按 [请求体](video-doubao.md) 提交 JSON；素材 URL 使用公网可访问的 HTTP(S) 地址。
2. HTTP `200` / `202` 后，从根对象或 `data` 中读取 `id`、`task_id`、`video_id`、`taskId`、`videoId`，保存任务 ID。
3. 查询同一任务，按响应的 `Retry-After` 控制查询频率；查询超时或未知状态时保留 ID，以便后续重查。
4. 成功状态并取得结果 URL 后才完成交付；失败时保留任务 ID 与错误信息。

## 状态与结果

响应有 `data` 对象时先读取它，否则读取根对象。状态兼容 `status` / `state`，进度兼容 `progress` / `percentage` / `percent`；还可回退到嵌套 `data` 或根对象的同名字段。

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

`results` 为数组时保留全部有效 `results[*].url`。从最终 URL 下载产物；[ComfyUI 与 PSD](comfyui.md) 按各自的媒体类型解析结果。
