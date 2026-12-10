# xinbao-api Skill

供其他项目接入心宝 API 的最小参考：模型 ID、请求参数、JSON／curl 示例、异步任务查询和结果解析。

开发者可下载或直接阅读单文件指南。它包含鉴权、端点、模型表、JSON 示例和任务查询方式。[心宝 API 接入参考](API.md)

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
bash scripts/xinbao_curl_examples.sh async-nb3-submit
bash scripts/xinbao_curl_examples.sh happywan-video
bash scripts/xinbao_curl_examples.sh async-image-batch-get img_a img_b
```

参考素材中的 `example.com` 需替换为真实公网地址。版本见 `VERSION` 与 [CHANGELOG.md](CHANGELOG.md)。

## 文档生成与发布

修改 API 说明时，将这次的概要写入 `CHANGELOG.md` 顶部的「未发布」条目。已有该条目时，替换其中的概要。发布时将条目标题改为版本和日期。`API.md` 在目录前展示第一条更新记录。

修改 `references/`、`CHANGELOG.md` 或 `VERSION` 后，用 Python 3 生成 `API.md`，再将生成的文档与源文件一起提交。

```bash
python3 scripts/build_api_docs.py
python3 scripts/build_api_docs.py --check
```

每次克隆后运行 `git config --local core.hooksPath .githooks` 启用本地推送门禁。门禁校验本次推送的提交。GitHub Actions 也会校验分支及标签推送和 Pull Request。

创建与 `VERSION` 对应的 `v<版本>` 标签并发布 GitHub Release 后，工作流会为该版本附上 `xinbao-api-v<版本>.md`。[GitHub Releases](https://github.com/98624017/xinbao-api-skill/releases)
