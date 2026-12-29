# 接入入口

## 鉴权与 Base URL

```http
Authorization: Bearer <API_KEY>
Content-Type: application/json
```

GET 请求只需鉴权头。

| 名称 | Base URL | 用途 |
| --- | --- | --- |
| `MAIN_BASE` | `https://api.xinbao-ai.com` | 聊天、视频与音频生成、图片工具、PSD 分层 |
| `ASYNC_BASE` | `https://async.xinbao-ai.com` | 异步生图与图片任务查询 |

## 端点

| 能力 | Base | 方法与路径 |
| --- | --- | --- |
| 多模态聊天 | `MAIN_BASE` | `POST /v1/chat/completions` |
| Gemini 异步生图 | `ASYNC_BASE` | `POST /v1beta/models/{model}:generateContent` |
| GPT Image、Seedream、Midjourney、Muse 异步生图 | `ASYNC_BASE` | `POST /v1/images/generations` |
| 生图单任务查询 | `ASYNC_BASE` | `GET /v1/tasks/{id}` |
| 生图批量查询 | `ASYNC_BASE` | `POST /v1/tasks/batch-get` |
| 生图首图跳转 | `ASYNC_BASE` | `GET /v1/tasks/{id}/content` |
| 视频与音频生成、图片工具、PSD 分层提交 | `MAIN_BASE` | `POST /v1/videos` |
| 视频与音频生成、图片工具、PSD 分层查询 | `MAIN_BASE` | `GET /v1/videos/{id}` |

异步生图与视频生成的参考素材使用公网 HTTP(S) URL，Seed Audio 1.5 的素材使用公网 HTTPS 直链。提交响应中的相对 `polling_url`、`content_url` 按提交所用 Base URL 解析。`/v1/videos` 的结果类型由具体模型决定。

## 用 curl 提交 JSON

将选定的 JSON 示例保存为 `request.json`。在当前 shell 中设置 `XINBAO_API_KEY`，再按上表将 `POST_URL` 设为 Base URL 与提交路径拼接后的完整地址。

```bash
curl -sS "$POST_URL" \
  -H "Authorization: Bearer $XINBAO_API_KEY" \
  -H 'Content-Type: application/json' \
  --data-binary @request.json
```

## 错误处理

| 响应 | 处理 |
| --- | --- |
| `400` | 读取错误详情，核对模型、字段类型、参数及素材 |
| `401/403` | 核对 Key、Bearer 格式与权限 |
| `404` / `invalid_model` | 核对模型 ID、端点及账号可用性 |
| `429` | 按 `Retry-After` 退避 |
| 生图 `/content` 返回 `409 task_not_ready` | 继续查询原任务 |
| 任务 `failed` | 读取 `error.code`、`error.message`，结束该任务轮询 |
| 提交后断连或任务 `uncertain` | 核对远端任务后再决定是否重新提交 |

已取得任务 ID 后通过查询恢复进度。等待超时不表示远端取消；创建请求结果不确定时，自动重发可能创建重复任务。
