# Changelog

## 0.2.0 - 2026-12-03

### 改进

- 按前端名称查找生图和视频模型的 API ID。参考文档提供请求参数、示例、异步任务查询和结果解析。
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
