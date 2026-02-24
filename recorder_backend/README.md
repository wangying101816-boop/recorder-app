# 录音机后端

提供 `POST /api/upload`：上传音频文件，返回 `{ "transcript": "...", "summary": "..." }`。

## 运行

```bash
cd recorder_backend
pip install -r requirements.txt
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

- 模拟器访问：`http://10.0.2.2:8000`
- 本机/局域网：`http://<本机IP>:8000`

## 配置

- **Mock 模式（默认）**：不上传真实 ASR/LLM，直接返回模拟转写与摘要。
- **真实 ASR**：设置环境变量 `USE_REAL_ASR=1`，并在项目根目录配置好 funasr 与 SenseVoice 模型，后端会调用 `recorder_backend/run_asr.py` 进行转写。
- **真实摘要**：设置 `OPENAI_API_KEY` 或 `DEEPSEEK_API_KEY`，可选 `SUMMARY_API_BASE`（如 `https://api.deepseek.com`）、`OPENAI_MODEL`。

## 接口

- `POST /api/upload`：form-data 字段 `file`，音频文件（wav/mp3/m4a 等）。返回 `{ "transcript": "转写文本", "summary": "摘要" }`。
- `GET /health`：健康检查。
