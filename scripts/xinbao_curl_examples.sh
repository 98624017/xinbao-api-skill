#!/usr/bin/env bash
set -euo pipefail

MAIN_BASE="${MAIN_BASE:-https://api.xinbao-ai.com}"
ASYNC_BASE="${ASYNC_BASE:-https://async.xinbao-ai.com}"

usage() {
  cat <<'EOF'
Usage: XINBAO_API_KEY=... ./scripts/xinbao_curl_examples.sh <command> [args]

Commands:
  chat
  async-image-submit
  async-nb3-submit
  async-nb3-vip-submit
  async-gpt-image-submit
  async-gpt-image-oai-submit
  async-sunburst-image-submit
  async-mj-submit                      (Midjourney 8.1, 标准, 3:2)
  async-muse-image-submit              (Muse image 2.0, 2K, 1:1)
  async-seedream-submit
  async-seedream-5-5-submit              (固定比例, 2K)
  async-seedream-5-5-office-submit       (固定比例, 3K, 16:9)
  async-seedream-5-5-office-size-submit  (自由比例, 750x8000, 无 3K 档)
  async-image-poll <task_id>
  async-image-batch-get <task_id> [task_id ...]  (1–100 IDs; requires jq)
  seedance-office-video       (全能官SD2.5, 720p)
  sd-video                    (SD2.5pro 特价, 480p)
  minimax-video
  minimax-h3v-video           (MiniMax H3V, 1080p)
  kling-video                 (可灵 4.5 预览, 1080p)
  muse-video                  (Muse video 2.0, 720p, 4–60 秒)
  muse-per-call-video         (Muse video 2.0, 720p, 4–30 秒)
  magi-2-5-video              (Magi-2.5, 1080p, 5–30 秒)
  wan-video                   (Wan3.0)
  happywan-video              (HappyWan 全参版, 480p)
  happywan-image-audio-video  (HappyWan 图音版, 720p)
  happywan-special-video      (HappyWan 特价版, 720p)
  omni-video                  (O Flash 1.2)
  video-poll <task_id>
  comfyui

Environment: MAIN_BASE, ASYNC_BASE override the original API addresses.
Replace the example.com reference image in comfyui with a public image URL.
EOF
}

case "${1:---help}" in
  -h|--help) usage; exit 0 ;;
  magi-video) printf '旧 Magi-2 示例已停用。使用 Magi-2.5 请运行 magi-2-5-video。\n' >&2; exit 2 ;;
  chat|async-image-submit|async-nb3-submit|async-nb3-vip-submit|async-gpt-image-submit|async-gpt-image-oai-submit|\
  async-mj-submit|async-muse-image-submit|\
  async-sunburst-image-submit|async-seedream-submit|async-seedream-5-5-submit|\
  async-seedream-5-5-office-submit|async-seedream-5-5-office-size-submit|\
  async-image-poll|async-image-batch-get|seedance-office-video|seedance-video|sd-video|minimax-video|\
  minimax-h3v-video|kling-video|muse-video|muse-per-call-video|magi-2-5-video|\
  wan-video|happywan-video|happywan-image-audio-video|happywan-special-video|omni-video|video-poll|comfyui) ;;
  *) printf 'Unknown command: %s\n' "$1" >&2; usage >&2; exit 2 ;;
esac

: "${XINBAO_API_KEY:?Set XINBAO_API_KEY first}"

auth_header() {
  printf 'Authorization: Bearer %s' "$XINBAO_API_KEY"
}

chat_completion() {
  curl -sS -N "${MAIN_BASE}/v1/chat/completions" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "gemini-3-flash-c",
      "messages": [
        {
          "role": "user",
          "content": [
            { "type": "text", "text": "请只回复 OK" }
          ]
        }
      ],
      "max_tokens": 16,
      "temperature": 0.1,
      "stream": true
    }'
}

async_image_submit() {
  curl -sS "${ASYNC_BASE}/v1beta/models/gemini-3-pro-image-preview-vip:generateContent" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "contents": [
        {
          "role": "user",
          "parts": [
            { "text": "生成一张黄色香蕉产品图，纯色背景，棚拍光效。" }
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
    }'
}

async_nb3_submit() {
  curl -sS "${ASYNC_BASE}/v1beta/models/$1:generateContent" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "contents": [{
        "role": "user",
        "parts": [{ "text": "生成一只白色咖啡杯，输出带 Alpha 通道的透明背景 PNG。" }]
      }],
      "generationConfig": {
        "responseModalities": ["IMAGE"],
        "imageConfig": {
          "output": "url",
          "aspectRatio": "1:1",
          "imageSize": "2K",
          "background": "TRANSPARENT"
        },
        "thinkingConfig": { "thinkingLevel": "MEDIUM" }
      }
    }'
}

async_gpt_image_submit() {
  curl -sS "${ASYNC_BASE}/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "gpt-image-2.6",
      "prompt": "创建图片,一张黄色香蕉产品图，白底，简洁棚拍风格。",
      "size": "2048x1152",
      "response_format": "url"
    }'
}

async_gpt_image_oai_submit() {
  curl -sS "${ASYNC_BASE}/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "gpt-image-2-oai",
      "prompt": "创建图片,一双鞋子的专业商业拍摄，背景干净，材质细节清晰。",
      "quality": "medium",
      "response_format": "url",
      "size": "2048x1152"
    }'
}

async_sunburst_image_submit() {
  curl -sS "${ASYNC_BASE}/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "gpt-image-2.6-sunburst-max-oai",
      "prompt": "创建图片,一张精致的腕表广告，金属细节清晰，光线自然。",
      "quality": "xhigh",
      "size": "2048x1152",
      "response_format": "url"
    }'
}

async_mj_submit() {
  curl -sS "$ASYNC_BASE/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "mj_fast_imagine",
      "prompt": "海边灯塔，晨雾中的暖色灯光 --s 150",
      "style": "8.1",
      "quality": "sd",
      "size": "3:2",
      "response_format": "url"
    }'
}

async_muse_image_submit() {
  curl -sS "$ASYNC_BASE/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "muse-image-2.0",
      "prompt": "一只青瓷咖啡杯放在浅色木桌上，晨光从窗边照入。",
      "size": "2K",
      "aspect_ratio": "1:1",
      "response_format": "url"
    }'
}

async_seedream_submit() {
  curl -sS "${ASYNC_BASE}/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "doubao-seedream-5-0",
      "prompt": "一张简洁的咖啡产品海报，柔和自然光,1:1",
      "size": "2k",
      "n": 1,
      "watermark": false,
      "response_format": "url"
    }'
}

async_seedream_5_5_submit() {
  curl -sS "${ASYNC_BASE}/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "seedream-5.5",
      "prompt": "一张简洁的咖啡产品海报，柔和自然光。",
      "size": "2K",
      "aspect_ratio": "1:1",
      "n": 1,
      "watermark": false,
      "response_format": "url"
    }'
}

async_seedream_5_5_office_submit() {
  curl -sS "${ASYNC_BASE}/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "seedream-5.5-office",
      "prompt": "生成横版咖啡海报，杯身居中，柔和自然光。",
      "size": "3K",
      "aspect_ratio": "16:9",
      "n": 1,
      "watermark": false,
      "response_format": "url"
    }'
}

async_seedream_5_5_office_size_submit() {
  curl -sS "${ASYNC_BASE}/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "seedream-5.5-office-size",
      "prompt": "生成咖啡杯商品详情长图，从上到下展示外观、釉色与杯底细节。",
      "size": "750x8000",
      "n": 1,
      "watermark": false,
      "response_format": "url"
    }'
}

async_image_poll() {
  local task_id="${1:?usage: async_image_poll <task_id>}"
  curl -sS "${ASYNC_BASE}/v1/tasks/${task_id}" \
    -H "$(auth_header)"
}

async_image_batch_get() {
  if (( $# < 1 || $# > 100 )); then
    echo "usage: async-image-batch-get <task_id> [task_id ...] (1–100 IDs)" >&2
    return 2
  fi

  local payload
  payload="$(jq -cn --args '{ids: $ARGS.positional}' -- "$@")"

  curl -sS "${ASYNC_BASE}/v1/tasks/batch-get" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d "${payload}"
}

seedance_video_create() {
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "seedance-2.0-fast-720p",
      "prompt": "海边日出，镜头平稳向前推进，柔和的浪声。",
      "duration": 10,
      "ratio": "16:9",
      "generate_audio": true,
      "content": [
        {"type": "text", "text": "海边日出，镜头平稳向前推进，柔和的浪声。"}
      ]
    }'
}

product_video_create() {
  local model="$1"
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "'"$model"'",
      "prompt": "生成一段产品短视频：镜头环绕、光线柔和、背景简洁。",
      "duration": 5,
      "aspect_ratio": "9:16",
      "resolution": "'"${model##*-}"'",
      "audio": true
    }'
}

text_video_create() {
  local model="$1" resolution="$2"
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "'"$model"'",
      "prompt": "清晨的森林，镜头缓慢穿过树木，阳光洒落。",
      "duration": 6,
      "aspect_ratio": "16:9",
      "resolution": "'"$resolution"'"
    }'
}

wan_video_create() {
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "tyw3-wan3.0-1080p",
      "prompt": "生成一段产品广告短视频，镜头缓慢环绕，配以自然环境音。",
      "duration": 10,
      "aspect_ratio": "16:9",
      "resolution": "1080p",
      "audio": true
    }'
}

happywan_video_create() {
  local model="$1"
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "'"$model"'",
      "prompt": "海边日出，镜头平稳向前推进，配以自然浪声。",
      "duration": 5,
      "aspect_ratio": "16:9",
      "resolution": "'"${model##*-}"'",
      "audio": true
    }'
}

omni_video_create() {
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "tyom-gemini-omni-1.2-flash-1080p",
      "prompt": "海边日出，镜头平稳向前推进，暖色自然光。",
      "duration": 8,
      "resolution": "1080p",
      "aspect_ratio": "9:16",
      "audio": true
    }'
}

video_poll() {
  local task_id="${1:?usage: video_poll <task_id>}"
  curl -sS "${MAIN_BASE}/v1/videos/${task_id}" \
    -H "$(auth_header)"
}

comfyui_task_create() {
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "gqfd",
      "prompt": ".",
      "instanceType": "plus",
      "nodeInfoList": [
        {
          "nodeId": "308",
          "fieldName": "image",
          "fieldValue": "https://example.com/reference.jpg",
          "description": "upload image"
        },
        {
          "nodeId": "306",
          "fieldName": "value",
          "fieldValue": "false",
          "description": "4K output"
        }
      ]
    }'
}

case "${1:-}" in
  chat) chat_completion ;;
  async-image-submit) async_image_submit ;;
  async-nb3-submit) async_nb3_submit gemini-nano-banana-3 ;;
  async-nb3-vip-submit) async_nb3_submit gemini-nano-banana-3-vip ;;
  async-gpt-image-submit) async_gpt_image_submit ;;
  async-gpt-image-oai-submit) async_gpt_image_oai_submit ;;
  async-sunburst-image-submit) async_sunburst_image_submit ;;
  async-mj-submit) async_mj_submit ;;
  async-muse-image-submit) async_muse_image_submit ;;
  async-seedream-submit) async_seedream_submit ;;
  async-seedream-5-5-submit) async_seedream_5_5_submit ;;
  async-seedream-5-5-office-submit) async_seedream_5_5_office_submit ;;
  async-seedream-5-5-office-size-submit) async_seedream_5_5_office_size_submit ;;
  async-image-poll) async_image_poll "${2:-}" ;;
  async-image-batch-get) shift; async_image_batch_get "$@" ;;
  seedance-video)
    printf '%s\n' 'seedance-video 是兼容命令。请按 API.md 的旧 S2 迁移表选择官方 SD 路由。' >&2
    seedance_video_create
    ;;
  seedance-office-video) product_video_create ty25-sd-2.5-office-720p ;;
  sd-video) product_video_create ty25-seedance-2.5-480p ;;
  minimax-video) text_video_create ty-minimaxh3 2K ;;
  minimax-h3v-video) text_video_create tyh3-minimaxh3v-2k 1080p ;;
  kling-video) text_video_create ty25-kl4.5-1080p 1080p ;;
  muse-video) text_video_create tymu-muse2-video-720p 720p ;;
  muse-per-call-video) text_video_create tymu-muse2c-video-720p 720p ;;
  magi-2-5-video) product_video_create ty25-magi-2.5c-1080p ;;
  wan-video) wan_video_create ;;
  happywan-video) happywan_video_create tyw3-wan4.0-480p ;;
  happywan-image-audio-video) happywan_video_create tyw3a-wan4.0-720p ;;
  happywan-special-video) happywan_video_create tyw3-wan4c-720p ;;
  omni-video) omni_video_create ;;
  video-poll) video_poll "${2:-}" ;;
  comfyui) comfyui_task_create ;;
esac
