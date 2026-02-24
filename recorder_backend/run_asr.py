# 可选：在工作区有 funasr 时用于真实 ASR。用法: python run_asr.py <audio_path>
import sys
from pathlib import Path

def main():
    if len(sys.argv) < 2:
        print("（未提供音频路径）", file=sys.stderr)
        sys.exit(1)
    path = Path(sys.argv[1])
    if not path.exists():
        print("（文件不存在）", file=sys.stderr)
        sys.exit(1)
    try:
        from funasr import AutoModel
        model = AutoModel(model="iic/SenseVoiceSmall", model_revision="v1.0.0")
        result = model.generate(str(path), batch_size_s=300)
        if result and len(result) > 0 and isinstance(result[0], dict):
            text = result[0].get("text") or result[0].get("text_out") or str(result[0])
        else:
            text = str(result) if result else ""
        print(text or "（无转写结果）")
    except Exception as e:
        print("（ASR 错误: " + str(e) + "）", file=sys.stderr)
        sys.exit(1)

if __name__ == "__main__":
    main()
