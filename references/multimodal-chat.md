# 多模态聊天

使用 [quickstart.md](quickstart.md) 的 `MAIN_BASE`：

```text
POST /v1/chat/completions
```

## 模型与字段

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

## 图片理解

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

## spft 视频理解

该接口的兼容格式将视频 data URL 放入 `image_url.url`，并省略 `max_tokens`：

```json
{
  "model": "spft",
  "stream": true,
  "messages": [
    {
      "role": "user",
      "content": [
        { "type": "image_url", "image_url": { "url": "data:video/mp4;base64,<BASE64_VIDEO>" } },
        { "type": "text", "text": "按镜头描述这段视频。" }
      ]
    }
  ]
}
```

将 `<BASE64_VIDEO>` 替换为实际视频的 base64。

## 结果解析

- SSE：逐条解析 `data:` JSON，拼接 `choices[*].delta.content`，收到 `[DONE]` 后结束；中途断流应报告结果不完整。
- 完整 JSON：读取 `choices[0].message.content`。
- content 为字符串时直接使用；为数组时只拼接 `type: "text"` 的 `text`。
- 结构化输出再按目标 schema 校验。响应 `model` 可能是渠道映射后的 ID，与请求值不同。
