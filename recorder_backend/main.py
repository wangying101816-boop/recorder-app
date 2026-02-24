"""
录音机后端：上传音频 → ASR 转写 → AI 摘要
默认返回 mock 数据；可配置使用本地 SenseVoice/funasr 或云 API。
"""
import os
import tempfile
import subprocess
import sys
from pathlib import Path

from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="Recorder Backend")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 可选：LLM 摘要 API（如 OPENAI_API_KEY、DEEPSEEK_API_KEY）
SUMMARY_API_KEY = os.environ.get("OPENAI_API_KEY") or os.environ.get("DEEPSEEK_API_KEY")
SUMMARY_BASE_URL = os.environ.get("SUMMARY_API_BASE")  # 例如 DeepSeek: https://api.deepseek.com
USE_REAL_ASR = os.environ.get("USE_REAL_ASR", "").lower() in ("1", "true", "yes")
# 工作区路径，用于加载 funasr 模型（若 USE_REAL_ASR=1）
WORKSPACE_ROOT = Path(__file__).resolve().parent.parent


def get_audio_duration_seconds(path: str) -> float:
    """用 ffprobe 或简单估算获取时长（秒）。"""
    try:
        out = subprocess.check_output(
            [
                "ffprobe", "-v", "error", "-show_entries", "format=duration",
                "-of", "default=noprint_wrappers=1:nokey=1", path
            ],
            stderr=subprocess.DEVNULL,
            text=True,
        )
        return float(out.strip())
    except Exception:
        return 0.0


def mock_asr(audio_path: str) -> str:
    duration = get_audio_duration_seconds(audio_path)
    return f"（模拟转写）这是一段约 {int(duration)} 秒的录音内容。实际使用时请配置 ASR 或云 API。"


def mock_summary(transcript: str) -> str:
    return "（模拟摘要）这是一段录音的模拟摘要。配置 LLM API 后可生成真实要点总结。"


def real_asr(audio_path: str) -> str:
    """使用工作区内的 funasr/SenseVoice 做转写（需 Python 环境与依赖）。"""
    script = WORKSPACE_ROOT / "recorder_backend" / "run_asr.py"
    if not script.exists():
        return "（未找到 run_asr.py，请使用 mock 或配置 ASR）"
    try:
        env = os.environ.copy()
        env["PYTHONPATH"] = str(WORKSPACE_ROOT)
        out = subprocess.run(
            [sys.executable, str(script), str(audio_path)],
            capture_output=True,
            text=True,
            timeout=120,
            cwd=str(WORKSPACE_ROOT),
            env=env,
        )
        if out.returncode == 0 and out.stdout:
            return out.stdout.strip()
        return "（ASR 执行失败）" + (out.stderr or "")[:200]
    except subprocess.TimeoutExpired:
        return "（ASR 超时）"
    except Exception as e:
        return "（ASR 异常: " + str(e) + "）"


def real_summary(transcript: str) -> str:
    """调用 LLM API 生成摘要（示例：OpenAI/DeepSeek 兼容）。"""
    if not SUMMARY_API_KEY:
        return mock_summary(transcript)
    try:
        import httpx
        base = (SUMMARY_BASE_URL or "https://api.openai.com").rstrip("/")
        url = f"{base}/v1/chat/completions"
        payload = {
            "model": os.environ.get("OPENAI_MODEL", "gpt-3.5-turbo"),
            "messages": [
                {"role": "user", "content": f"请对以下录音转写文本做简短要点总结（3～5 条）：\n\n{transcript}"}
            ],
            "max_tokens": 500,
        }
        with httpx.Client(timeout=30) as client:
            r = client.post(url, json=payload, headers={"Authorization": f"Bearer {SUMMARY_API_KEY}"})
            r.raise_for_status()
            data = r.json()
            content = (data.get("choices") or [{}])[0].get("message", {}).get("content", "")
            return content.strip() if content else mock_summary(transcript)
    except Exception as e:
        return mock_summary(transcript) + " （摘要 API 错误: " + str(e) + "）"


@app.post("/api/upload")
async def upload_audio(file: UploadFile = File(...)):
    if not file.filename or not any(file.filename.lower().endswith(ext) for ext in (".wav", ".mp3", ".m4a", ".aac", ".ogg", ".webm")):
        raise HTTPException(400, "请上传音频文件（wav/mp3/m4a 等）")
    suffix = Path(file.filename).suffix or ".m4a"
    with tempfile.NamedTemporaryFile(delete=False, suffix=suffix) as tmp:
        content = await file.read()
        tmp.write(content)
        tmp_path = tmp.name
    try:
        transcript = real_asr(tmp_path) if USE_REAL_ASR else mock_asr(tmp_path)
        summary = real_summary(transcript)
        return {"transcript": transcript, "summary": summary}
    finally:
        try:
            os.unlink(tmp_path)
        except Exception:
            pass


@app.get("/health")
def health():
    return {"status": "ok"}
