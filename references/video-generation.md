# 视频 API

下表按客户端显示名称列出 `POST /v1/videos` 的实际请求 ID。Base URL 与鉴权见[接入准备](quickstart.md)。

## 模型与输入

新建视频使用 `unified` 请求体。`model` 填对应分辨率的完整 ID，`resolution` 填分辨率，`duration` 填整数秒。Wan VIP 的 `resolution` 填 `720p` 或 `1080p`。[请求字段](video-doubao.md#unified)

常用 `aspect_ratio` 为 `21:9`、`16:9`、`4:3`、`1:1`、`3:4`、`9:16`。Wan 系列支持 `16:9`、`4:3`、`1:1`、`3:4`、`9:16`。O Flash1.2 支持 `16:9` 和 `9:16`。

以下参考积分取自第 35 版计价目录。

### 全能视频 SD

客户端新建草稿默认使用 `ty25-sd-2.5-office-720p`，10 秒、`16:9`，开启音频。参考素材上限按图片、视频、音频和合计列出。

| 显示名称 | API `model` | 分辨率 | 输出秒数 | 图 / 视频 / 音频 / 合计 | 积分/输出秒 |
| --- | --- | --- | --- | --- | --- |
| 全能官SD2Mini | `ty-sdmini-2.0-office-480p` / `ty-sdmini-2.0-office-720p` | `480p` / `720p` | 5–15 | 9 / 3 / 3 / 15 | 9.6 / 15 |
| 全能官SD2Fast | `ty-sdfast-2.0-office-480p` / `ty-sdfast-2.0-office-720p` | `480p` / `720p` | 5–15 | 9 / 3 / 3 / 15 | 15 / 24 |
| 全能官SD2.5 | `ty25-sd-2.5-office-480p` / `ty25-sd-2.5-office-720p` | `480p` / `720p` | 5–30 | 30 / 10 / 10 / 50 | 24 / 39 |
| 全能官SD2.5Flash | `ty25-sdflash-2.5-office-720p` | `720p` | 5–30 | 无视频 30 / 0 / 10 / 40，有视频 10 / 5 / 5 / 20 | 33 |
| 全能官SD2.6 | `ty25-sd-2.6-office-720p` | `720p` | 5–30 | 30 / 10 / 10 / 50 | 39，含参考视频时为 57 |
| 全能官SD2.6Flash | `ty25-sdflash-2.6-office-720p` | `720p` | 5–30 | 10 / 5 / 5 / 20 | 12，含参考视频时为 18 |

双分辨率模型的单价按表内分辨率顺序列出，含参考视频时仍按输出秒数计费。参考视频单段至少 2 秒。SD2Mini 和 SD2Fast 的单段及累计上限均为 15 秒，其他官方 SD 均为 30 秒。[请求示例](video-doubao.md#全能视频-sd-示例)

### SD 特价

| 显示名称 | API `model` | 分辨率 | 输出秒数 | 图 / 视频 / 音频 / 合计 | 参考单价 |
| --- | --- | --- | --- | --- | --- |
| SD2.6pro特价(图音版) | `ty25a-seedance-2.6-720p` | `720p` | 5–30 | 10 / 0 / 5 / 15 | 33 积分/输出秒 |
| SD2.5flash特价 | `ty25-seedanceflash-2.5-720p` | `720p` | 5–30 | 10 / 5 / 5 / 20 | 27 积分/秒 |
| SD2.5pro特价 | `ty25-seedance-2.5-480p` / `ty25-seedance-2.5-720p` / `ty25-seedance-2.5-1080p` | `480p` / `720p` / `1080p` | 5–30 | 10 / 5 / 5 / 20 | 480p 和 720p 为 33 积分/秒，1080p 为 48 积分/秒 |
| SD2.6flash特价(次) | `ty25-seedanceflashc-2.6-720p` | `720p` | 5–30 | 10 / 5 / 5 / 20 | 330 积分/次 |
| SD2.6pro特价(次) | `ty25-sd26proc-720p` | `720p` | 5–30 | 10 / 5 / 5 / 20 | 450 积分/次 |
| SD2.5pro特价(次) | `ty25-sd25proc-720p` | `720p` | 5–30 | 10 / 5 / 5 / 20 | 420 积分/次 |
| SD2.0pro特价(图文·次) | `ty-sd2pro2c` | `720p` | 5–15 | 9 / 0 / 0 / 9 | 120 积分/次 |
| SD2.0pro特价(次) | `ty-sd2proc` | `720p` | 5–15 | 9 / 3 / 3 / 15 | 330 积分/次 |

`ty25-sd25proc-720p` 和 `ty25-sd26proc-720p` 支持纯文生和全部六种常用比例。参考视频单段至少 2 秒，`ty-sd2proc` 的单段及累计上限均为 15 秒，其余支持视频参考的 SD 特价路由均为 30 秒。

### 其他视频与音频模型

| API `model` | 显示名称 | 分辨率 | 输入能力 | 请求格式 |
| --- | --- | --- | --- | --- |
| `tyom-gemini-omni-1.2-flash-720p` / `tyom-gemini-omni-1.2-flash-1080p` / `tyom-gemini-omni-1.2-flash-4k` | O Flash1.2(次) | `720p` / `1080p` / `4K` | 文本、图、视频参考 | [unified](video-doubao.md#unified) |
| `ty-minimaxh3` | Minimax H3(图音·次) | `2K` | 文本、图、音频参考 | [unified](video-doubao.md#unified) |
| `tyh3-minimaxh3v-768p` / `tyh3-minimaxh3v-2k` | Minimax H3(全参·次) | `768p` / `2K` | 文本、图、最多 1 段视频、音频参考 | [unified](video-doubao.md#unified) |
| `ty25-kl4.5c-480p` | 可灵4.5预览(图文·次) | `480p` | 文本、最多 2 张首尾帧参考图 | [可灵 4.5 预览](video-doubao.md#可灵-45-预览) |
| `tyw3-wan3.0-720p` / `tyw3-wan3.0-1080p` / `tyw3-wan3.0vip-720p` / `tyw3-wan3.0vip-1080p` | Wan3.0 | `720p` / `1080p` | 文本、图、视频、音频参考 | [unified](video-doubao.md#unified) |
| `tyw3-wan3c-720p` | Wan3.0特价(次) | `720p` | 文本、图、视频、音频参考 | [unified](video-doubao.md#unified) |
| `tyw3-wan3c2-480p` / `tyw3-wan3c2-720p` | Wan3.0速刷(次) | `480p` / `720p` | 文本、图、最多 1 段视频、音频参考 | [Wan3.0 速刷](video-doubao.md#wan30-速刷) |
| `tyw3-wan4.0-480p` / `tyw3-wan4.0-720p` / `tyw3-wan4.0-1080p` | HappyWan（全参版） | `480p` / `720p` / `1080p` | 文本、图、视频、音频参考 | [unified](video-doubao.md#happywan) |
| `tyw3a-wan4.0-720p` / `tyw3a-wan4.0-1080p` | HappyWan（图音版） | `720p` / `1080p` | 文本、图、音频参考 | [unified](video-doubao.md#happywan) |
| `tyw3-wan4c-480p` / `tyw3-wan4c-720p` | HappyWan特价(次) | `480p` / `720p` | 文本、图、视频、音频参考 | [unified](video-doubao.md#happywan) |
| `tyau-seed-audio-1.5` | Seed Audio 1.5 | 省略 | 按模式使用文本、视频和参考音频 | [五种音频模式](video-doubao.md#模式与参数) |

### 旧客户端兼容

- `ty25-seedanceflash-2.5-480p`、`ty-sd2fastc` 已退出新客户端选型。`ty-sd2proc` 的 `480p` 为旧客户端选项。
- Magi-2 的 `ty-magi2c-720p` 和 `ty-magi2c-1080p` 用于识别历史任务。

#### 旧 S2 迁移

全能视频 S2、S2 Fast 和 S2.5 转为兼容项，停止日常维护。已有集成应尽快改用现行路由。已受理任务继续用原任务 ID 查询。

| 旧 `model` | 建议迁移的 `model` | `resolution` |
| --- | --- | --- |
| `seedance-2.0-480p` | `ty-sdmini-2.0-office-480p` | `480p` |
| `seedance-2.0-720p` | `ty-sdmini-2.0-office-720p` | `720p` |
| `seedance-2.0-fast-480p` | `ty-sdfast-2.0-office-480p` | `480p` |
| `seedance-2.0-fast-720p` | `ty-sdfast-2.0-office-720p` | `720p` |
| `seedance-2.5-480p` | `ty25-sd-2.5-office-480p` | `480p` |
| `seedance-2.5-720p` | `ty25-sd-2.5-office-720p` | `720p` |

提交前按所选模型核对时长、比例及素材上限，并将 `content` 请求改写为 `unified`。[全能视频 SD 限制](#全能视频-sd) · [字段迁移](video-doubao.md#content)

## 提交与查询

```text
POST /v1/videos
GET /v1/videos/{id}
```

1. 按 [请求体](video-doubao.md) 提交 JSON。视频生成的素材使用公网 HTTP(S) 地址，Seed Audio 1.5 的素材使用公网 HTTPS 直链。
2. HTTP `200` / `202` 后，从根对象或 `data` 中读取 `id`、`task_id`、`video_id`、`taskId`、`videoId`，保存任务 ID。
3. 查询同一任务，按响应的 `Retry-After` 控制查询频率；查询超时或未知状态时保留 ID，以便后续重查。
4. 成功状态并取得结果 URL 后才完成交付；失败时保留任务 ID 与错误信息。

## 状态与结果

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

Seed Audio 1.5 返回音轨，优先读取 `audio_url`。`metadata.media_type` 为 `audio` 时按音频播放。签名链接和兼容字段见 [音频结果](video-doubao.md#音频结果)。

`results` 为数组时保留全部有效 `results[*].url`。从最终 URL 下载产物，[ComfyUI 与 PSD](comfyui.md) 按各自的媒体类型解析结果。
