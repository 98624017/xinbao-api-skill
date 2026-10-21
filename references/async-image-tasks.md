# Gemini 异步生图

使用 [quickstart.md](quickstart.md) 的 `ASYNC_BASE`，从 [image-models.md](image-models.md) 选择路径中的模型：

```text
POST /v1beta/models/{model}:generateContent
```

例如模型 `gemini-3-pro-image-preview-vip`：

```json
{
  "contents": [
    {
      "role": "user",
      "parts": [
        { "text": "生成产品海报，保留参考产品的结构与材质。" },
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
      "imageSize": "2K"
    }
  }
}
```

文生图只保留文本 part；多参考图逐项加入 `parts`。心宝异步接口的 `inlineData.data` 使用公网图片 URL，`mimeType` 与图片格式保持一致。

提交响应、轮询与图片结果见 [async-tasks.md](async-tasks.md)。
