# Changelog

## 0.6.0 - 2026-12-29

### 新增

- [Midjourney](API.md#async-openai-image-tasks-midjourney) 和 [Muse image 2.0](API.md#async-openai-image-tasks-muse-image-20) 接入异步生图。Midjourney 支持版本选择、手动参数和多张候选图。
- [Muse video 2.0](API.md#video-doubao-muse-video-20) 提供按秒和按次两条 720p 路由。图片、视频、音频参考合计最多 10 项。

### 迁移与计价

- [可灵 4.5 预览](API.md#video-doubao-可灵-45-预览) 改用 480p 或 1080p 按秒路由，最多直传 9 张有序原图。旧按次 ID 仅用于历史任务。
- [Seedream 5.5 Office](API.md#async-openai-image-tasks-固定比例) 最低档改传 `1.5K`。MiniMax H3V 的 `-2k` 路由改传 `1080p`。普通 Wan3.0 的 1080p 档移除 `3:4`。[视频选型](API.md#video-generation-模型与输入)
- [官方 SD2.6Flash](API.md#video-generation-全能视频-sd) 每输出秒 15.6 积分，含参考视频时为 22.8 积分。[SD2.6flash 特价按秒版](API.md#video-generation-sd-特价) 的模型 ID 仍为 `ty25-seedanceflash-2.5-720p`。

## 0.5.0 - 2026-12-21

### 新增

- 同步全能视频 SD 六款模型、SD 特价新路由、Wan3.0 速刷和可灵 4.5 预览的请求 ID、素材限制与 `unified` 示例。[查看视频模型](API.md#video-generation-模型与输入)

### 改进

- 旧 S2 系列和全能图片2 lite 转为兼容项，停止日常维护，已有集成应尽快切换。[旧 S2 迁移](API.md#video-generation-旧-s2-迁移) · [全能图片2 lite 迁移](API.md#image-models-全能图片2-lite-迁移)
- 更新 Seedream 5.5 普通版请求示例，补齐新路由单价和官方 SD 含参考视频的计费规则。[视频模型与积分](API.md#video-generation-模型与输入)
- 在 `seedream-5.5-office-size` 的请求示例旁列出单边、总像素和宽高比限制，补充可用的边界尺寸。[查看支持范围](API.md#async-openai-image-tasks-自定义尺寸)

## 0.4.1 - 2026-12-17

### 新增

- Seed Audio 1.5 补齐视频配音、翻译配音、文本配音、视频音效和作曲的参数、示例与结果处理。[查看五种模式](API.md#video-doubao-模式与参数)

## 0.4.0 - 2026-12-17

### 新增

- [在线 API 文档](https://doc.xinbao-ai.com/) 随主分支更新，页首显示版本号、日期和 Skill 链接。
- Seedream 5.5 新增两款 Office。[普通版](API.md#async-openai-image-tasks-seedream-55) 2K 最便宜，需要 3K 选 [Office](API.md#async-openai-image-tasks-固定比例)，自由比例选 [Office Size](API.md#async-openai-image-tasks-自定义尺寸)（无 3K 档）。[对比尺寸与积分](API.md#image-models-seedream-55-怎么选)
- [全能图片3Vip](API.md#async-image-tasks-常规生图) 与全能图片3共用生图和[高清放大](API.md#async-image-tasks-高清放大)请求格式。
- HappyWan 新增[图音版](API.md#video-doubao-happywan-图音版)和[按次特价版](API.md#video-doubao-happywan-全参版与特价版)。
- [Seed Audio 1.5](API.md#video-doubao-视频配音) 支持视频配音。

## 0.3.0 - 2026-12-10

### 新增

- 独立的 `API.md` 汇总鉴权、模型、curl 示例和任务查询，开头展示最近更新。推送时校验指南，GitHub Release 附上与标签对应的 Markdown。
- 全能图片3（`gemini-nano-banana-3`）支持异步生成 8K 图片，可指定透明背景和思考强度。curl 脚本中的 `async-nb3-submit` 提供请求示例。
- HappyWan（Wan4.0）新增 480p、720p 和 1080p 路由，可生成 5–45 秒视频。指南说明图片、视频和音频的参考限制，`happywan-video` 提供 480p 请求示例。

### 改进

- 解析 Gemini 任务时跳过思考草稿图。SD2.5 特价路由的参考素材上限同步为 10 张图、5 段视频和 5 段音频。

### 迁移

- Seedream 5 Pro 的旧 `async-seedream-pro-submit` 示例可改用 `async-seedream-5-5-submit`，使用 `size: "2K"` 和 `aspect_ratio`。

## 0.2.0 - 2026-12-03

### 改进

- 按模型名称查找生图和视频模型的 API ID。参考文档提供请求参数、示例、异步任务查询和结果解析。
- 生图新增 Seedream 5.5 与 GPT Image 透明 PNG 示例，Seedream 5 Pro 的竖版示例使用 `9:16`。
- 视频补齐 O Flash1.2、Magi-2、SD2.0 Fast、SD2.5 Flash、SD2.5 Pro 1080p 和 Wan3.0 VIP 与特价路由。SD2.0 Pro 补充视频和音频参考参数。
- 图片工具新增 `tmkt` 透明抠图，`qndg` 打光示例省略 `instanceType`。

### 迁移

- 生图统一使用异步接口。旧 `sync-image` 示例已移除，可用 `async-image-submit` 提交，再查询任务结果。
- 旧 GPT Image 2.5 路由改用 2.6。Sunburst 的 `xhigh` 和 `max` 使用 `gpt-image-2.6-sunburst-max-oai`。
- `omni-video` 改用 O Flash1.2 的统一请求体。对旧 `omni_flash` 系列请求，按目标分辨率选择新的模型 ID，并使用 `duration`、`resolution` 和对应的参考素材字段。

## 0.1.5 - 2026-04-25

### 改进
- 在 AI 视频分镜尺寸建议中显式标注 `16:9` 横版与 `9:16` 竖版推荐尺寸。

## 0.1.4 - 2026-04-24

### 改进
- 将 AI 视频分镜尺寸建议整理为独立的 `1K / 2K / 4K` 分档格式，和电商尺寸建议分开维护。

## 0.1.3 - 2026-04-24

### 新增
- 为 `gpt-image-2-oai` 增加独立的 AI 视频分镜尺寸建议区，覆盖横版、竖版、方形、超宽、4:3 与 3:4 分镜场景。

## 0.1.2 - 2026-04-24

### 修复
- 将生图路由建议改为默认优先异步任务流，避免网络差、耗时长或长连接中断导致失败。
- 明确 `https://api.xinbaoai.com` 只命名为同步生图入口，不再使用“异步兼容入口”表述。

## 0.1.1 - 2026-04-24

### 修复
- 修正 `https://api.xinbaoai.com` 的定位：该地址是主站同步生图入口，不是异步生图兼容入口。
- 移除异步生图参考文档和脚本中对 `api.xinbaoai.com` 的错误异步入口说明。

## 0.1.0 - 2026-04-24

### 新增
- 首次发布 `xinbao-api` skill 独立公开仓库。
- 支持多模态聊天、同步生图、Gemini 异步生图、GPT Image / OpenAI 风格异步生图、视频任务与 ComfyUI 工作流参考。
- 补充主站同步生图 Base URL：`https://api.xinbaoai.com`。
- 提供 curl 示例脚本与异步生图并发压测脚本。

### 维护
- 增加 `VERSION` 与 `CHANGELOG.md`，后续按语义化版本管理发布。
