# xinbao-api Skill

供其他项目接入心宝 API 的最小参考：模型 ID、请求参数、JSON／curl 示例、异步任务查询和结果解析。

- 开发者可阅读[在线文档](https://doc.xinbao-ai.com/)或单文件 [API.md](API.md)。
- Agent 从 [SKILL.md](SKILL.md) 按能力读取参考页。
- 程序可读取[模型索引](references/models.json)。各接口组的 `base` 对应[接入入口](references/quickstart.md)中的地址，`path` 为提交路径，`models` 的键是实际请求 ID。`legacy: true` 标记旧集成使用的 ID。部分模型还列出参数限制和参考积分。提交参考视频时如有 `referenceVideoCredits`，按此单价乘以输出秒数。

## 安装与更新

[在 skills.sh 查看 xinbao-api](https://skills.sh/98624017/xinbao-api-skill/xinbao-api)

```bash
npx skills add https://github.com/98624017/xinbao-api-skill --skill xinbao-api
npx skills update xinbao-api
```

## 模型接入

新接入可直接查看 [Midjourney](references/async-openai-image-tasks.md#midjourney)、[Muse 生图](references/async-openai-image-tasks.md#muse-image-20)、[Muse 视频](references/video-doubao.md#muse-video-20)和[可灵 4.5 多图参考](references/video-doubao.md#可灵-45-预览)的请求示例。

### Seedream 5.5 怎么选

| 需求 | 模型 ID | 尺寸 |
| --- | --- | --- |
| 常规生图，三款中最便宜 | `seedream-5.5` | 固定比例，2K |
| 需要 1.5K 或 3K | `seedream-5.5-office` | 固定比例，1.5K、2K、3K |
| 自由比例或指定宽高 | `seedream-5.5-office-size` | 自定义像素，无 3K 档 |

固定比例用 `aspect_ratio`，自定义宽高用 `size`。[尺寸限制与参考积分](references/image-models.md#seedream-55-怎么选) · [请求示例](references/async-openai-image-tasks.md#seedream-55)

## curl 示例

```bash
bash scripts/xinbao_curl_examples.sh --help
# 在本地设置 XINBAO_API_KEY 后运行：
bash scripts/xinbao_curl_examples.sh async-nb3-submit
bash scripts/xinbao_curl_examples.sh async-mj-submit
bash scripts/xinbao_curl_examples.sh async-muse-image-submit
bash scripts/xinbao_curl_examples.sh async-seedream-5-5-submit              # 普通版 2K
bash scripts/xinbao_curl_examples.sh async-seedream-5-5-office-submit       # 预设 3K、16:9
bash scripts/xinbao_curl_examples.sh async-seedream-5-5-office-size-submit  # 自定义 750x8000
bash scripts/xinbao_curl_examples.sh seedance-office-video
bash scripts/xinbao_curl_examples.sh muse-video
bash scripts/xinbao_curl_examples.sh kling-video
bash scripts/xinbao_curl_examples.sh happywan-video
bash scripts/xinbao_curl_examples.sh async-image-batch-get img_a img_b
```

参考素材中的 `example.com` 需替换为真实公网地址。版本见 `VERSION` 与 [CHANGELOG.md](CHANGELOG.md)。

## 文档生成与发布

修改 API 说明时，将这次的概要写入 `CHANGELOG.md` 顶部的「未发布」条目。已有该条目时，替换其中的概要。发布时将条目标题改为版本和日期。`API.md` 在目录前展示第一条更新记录。

现行模型变化时同步维护 `references/models.json`、对应参考页和 curl 模板。旧 S2 和全能图片2 lite 保留兼容标记与迁移说明，停止日常维护。[旧 S2 迁移](references/video-generation.md#旧-s2-迁移) · [全能图片2 lite 迁移](references/image-models.md#全能图片2-lite-迁移)

修改 `references/`、`CHANGELOG.md` 或 `VERSION` 后，用 Python 3 生成 `API.md`，再将生成的文档与源文件一起提交。

```bash
python3 scripts/build_api_docs.py
python3 scripts/build_api_docs.py --check
```

每次克隆后运行 `git config --local core.hooksPath .githooks` 启用本地推送门禁。门禁校验本次推送的提交。GitHub Actions 也会校验分支及标签推送和 Pull Request。

推送到 `master` 后，GitHub Actions 校验 `API.md`，用 `scripts/render_api.py` 渲染单页 HTML 并发布到 [doc.xinbao-ai.com](https://doc.xinbao-ai.com/)。校验失败时保留上一版。仓库密钥 `XINBAO_DOCS_PUBLISH_TOKEN` 与 Worker 密钥 `PUBLISH_TOKEN` 配对，日常更新文档无需重新部署 Worker。

创建与 `VERSION` 对应的 `v<版本>` 标签并发布 GitHub Release 后，工作流会为该版本附上 `xinbao-api-v<版本>.md`。[GitHub Releases](https://github.com/98624017/xinbao-api-skill/releases)
