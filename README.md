# CutCap – Offline AI Video Editor (Flutter Native)

## 1. Setup in VS Code
1. Extract `CutCap-Full-Project.zip` and open the `cutcap/` folder in VS Code.
2. Run:
   ```bash
   flutter create --platforms=windows,android,macos,ios .
   flutter pub get
   ```
3. Download offline AI model weights into `Documents/CutCap/ai_models/`:
   - `ggml-small.bin` (Whisper Small - MIT)
   - `nllb-200-600m-int8.onnx` (NLLB-200 Translation)
   - `tts-voices-pack.tar` (Sherpa-ONNX TTS)
   - `tessdata-fast-pack.tar` (Tesseract 5 OCR `khm`, `chi_sim`, `eng`)

## 2. Build Installers
- **Windows (`CutCap-Setup.exe`):** Run `flutter build windows --release`, then compile `scripts/CutCapInstaller.iss` using Inno Setup.
- **Android (`CutCap.apk`):** Run `flutter build apk --release`.
- **macOS / iOS:** Run `flutter build macos --release` or `flutter build ios --release` on macOS with Xcode.
- **Automated Cloud Build:** Push this repo to GitHub to trigger `.github/workflows/build_all.yml` and download `CutCap-Setup.exe` and `CutCap.apk` directly from GitHub Actions Artifacts.
