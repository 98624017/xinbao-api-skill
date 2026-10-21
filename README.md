# xinbao-api Skill

供其他项目接入心宝 API 的最小参考：模型 ID、请求参数、JSON／curl 示例、异步任务查询和结果解析。

## 安装与更新

```bash
npx skills add https://github.com/98624017/xinbao-api-skill --skill xinbao-api
npx skills update xinbao-api
```

从 [SKILL.md](SKILL.md) 按能力进入文档；Base URL 与鉴权见 [quickstart.md](references/quickstart.md)。覆盖多模态聊天、Gemini／GPT Image／Seedream 异步生图、视频生成、ComfyUI 和 PSD 分层。

## curl 示例

```bash
bash scripts/xinbao_curl_examples.sh --help
# 在本地设置 XINBAO_API_KEY 后运行：
bash scripts/xinbao_curl_examples.sh async-seedream-pro-submit
bash scripts/xinbao_curl_examples.sh seedance-video
bash scripts/xinbao_curl_examples.sh async-image-batch-get img_a img_b
```

参考素材中的 `example.com` 需替换为真实公网地址。版本见 `VERSION` 与 [CHANGELOG.md](CHANGELOG.md)。
