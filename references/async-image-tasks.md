# Gemini 异步生图

使用 [quickstart.md](quickstart.md) 的 `ASYNC_BASE`，从 [image-models.md](image-models.md) 选择路径中的模型：

```text
POST /v1beta/models/{model}:generateContent
```

以下用全能图片3（`gemini-nano-banana-3`）生成透明背景 PNG。

```json
{
  "contents": [
    {
      "role": "user",
      "parts": [
        { "text": "保留参考产品的结构与材质，生成带 Alpha 通道的透明背景 PNG。" },
        {
          "inlineData": {
            "mimeType": "image/png",
            "data": "https://example.com/reference.png"
          }
        }
      ]
    }
  ],
  "generationConfig": {
    "responseModalities": ["IMAGE"],
    "imageConfig": {
      "output": "url",
      "aspectRatio": "1:1",
      "imageSize": "2K",
      "background": "TRANSPARENT"
    },
    "thinkingConfig": {
      "thinkingLevel": "MEDIUM"
    }
  }
}
```

文生图只保留文本 part；多参考图逐项加入 `parts`。心宝异步接口的 `inlineData.data` 使用公网图片 URL，`mimeType` 与图片格式保持一致。

全能图片3 可通过 `imageConfig.background` 选择 `TRANSPARENT`、`AUTO` 或 `OPAQUE`，通过 `thinkingConfig.thinkingLevel` 选择 `MINIMAL`、`MEDIUM` 或 `HIGH`。[Gemini 通用参数](image-models.md#gemini)

提交响应、轮询与图片结果见 [async-tasks.md](async-tasks.md)。
