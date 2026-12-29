# ComfyUI 与 PSD API

Base URL 与鉴权见 [接入准备](quickstart.md)。以下任务均使用 `POST /v1/videos` 提交、`GET /v1/videos/{id}` 查询；示例 URL 替换为公网可访问的实际素材地址。

## ComfyUI 工作流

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

任务 ID、状态与错误字段按 [统一任务查询](video-generation.md) 解析。图片工作流保留全部 `results[*].url`；`sdsp` 取普通视频 URL 字段，或单项 `results[0].url`。成功状态和对应媒体 URL 都存在后再下载产物。

## PSD 分层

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
