# 异步生图任务流

Gemini、GPT Image、Seedream、Midjourney 和 Muse 生图共用以下任务接口，Base URL 为 [quickstart.md](quickstart.md) 中的 `ASYNC_BASE`。

## 提交响应

创建任务通常返回 `202 Accepted`：

```json
{
  "id": "img_example",
  "status": "accepted",
  "polling_url": "/v1/tasks/img_example",
  "content_url": "/v1/tasks/img_example/content"
}
```

保存非空 `id`，以及返回的查询、内容地址；相对地址按提交所用 Base URL 解析。兼容响应时，ID 也可能位于顶层或 `data` 下的 `task_id`、`taskId`。

## 查询

- 单任务：`GET /v1/tasks/{id}`。
- 多任务：`POST /v1/tasks/batch-get`，每次 `1–100` 个 ID。

```json
{
  "ids": ["img_a", "img_b"]
}
```

批量响应通过 `items[*].id` 关联原任务；`items[*]` 是任务快照，`next_poll_after_ms` 表示建议查询间隔。按服务端的 `next_poll_after_ms` 或 `Retry-After` 等待，缺省可每 `10s` 查询一次。只查询仍未结束的任务。

| 状态 | 处理 |
| --- | --- |
| `accepted`、`queued`、`running` | 继续查询 |
| `succeeded` | 提取结果 URL |
| `failed` | 读取 `error.code`、`error.message`，停止查询 |
| `uncertain` | 结果不确定，核对远端任务后再决定是否重新提交 |
| `not_found` | 核对任务 ID 与 Key，也可能表示该 Key 无权查看 |

缺少快照或返回未知状态时保留任务 ID，明确报告响应不完整，不能视为生成成功。等待超时后仍可用原 ID 继续查询。

## 图片结果

| 模型族 | 成功任务中的 URL |
| --- | --- |
| Gemini | 跳过 `thought: true` 的 part，再读取 `candidates[*].content.parts[*].inlineData.data` |
| GPT Image、Seedream、Midjourney、Muse image 2.0 | `result.data[*].url` |

Midjourney 一次请求可能返回多张候选图。按顺序保留全部有效 URL。若只返回一张拼合图，按一张图片处理。

批量响应在 `items[*]` 内使用同样路径。需要首图时，可在成功后请求 `content_url` 或 `GET /v1/tasks/{id}/content`：`302` 的 `Location` 为图片地址；`409 task_not_ready` 表示结果尚未就绪。

取得非空结果 URL 才算生成完成。下载外部图片时，API 鉴权头仅发送给已配置的 API 入口。
