# Gemini 异步生图

使用 [quickstart.md](quickstart.md) 的 `ASYNC_BASE`，从 [image-models.md](image-models.md) 选择路径中的模型：

```text
POST /v1beta/models/{model}:generateContent
```

## 常规生图

以下用全能图片3（`gemini-nano-banana-3`）生成透明背景 PNG。使用全能图片3Vip 时，将路径中的模型 ID 换为 `gemini-nano-banana-3-vip`，请求体相同。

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

全能图片3和全能图片3Vip 可通过 `imageConfig.background` 选择 `TRANSPARENT`、`AUTO` 或 `OPAQUE`，通过 `thinkingConfig.thinkingLevel` 选择 `MINIMAL`、`MEDIUM` 或 `HIGH`。可选尺寸见 [Gemini 通用参数](image-models.md#gemini)。

## 高清放大

全能图片3和全能图片3Vip 也可以放大一张图片。以下示例提交到 `POST /v1beta/models/gemini-nano-banana-3-vip:generateContent`。

```json
{
  "contents": [
    {
      "role": "user",
      "parts": [
        { "inlineData": { "mimeType": "image/webp", "data": "https://example.com/product.webp" } }
      ]
    }
  ],
  "generationConfig": {
    "responseModalities": ["IMAGE"],
    "imageConfig": { "output": "url", "task": "UPSCALE", "imageSize": "4K" }
  }
}
```

`parts` 只放一张公网图片，`mimeType` 使用实际的 `image/jpeg`、`image/png` 或 `image/webp`。`imageSize` 只选 `2K`、`4K` 或 `8K`。省略文本、`aspectRatio`、`background` 和 `thinkingConfig`。

提交响应、轮询与图片结果见 [async-tasks.md](async-tasks.md)。
