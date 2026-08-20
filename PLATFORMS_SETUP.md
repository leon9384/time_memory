# macOS / iOS / Android 原生壳

`flutter create --platforms=macos,ios,android .` 用于生成三个平台的原生工程。

## 操作步骤

```bash
cd time_memory
flutter create --platforms=macos,ios,android --project-name=time_memory --org=com.timememo .
```

执行后会在当前目录生成：

- `macos/` —— macOS Runner 工程
- `ios/` —— iOS Runner 工程
- `android/` —— Android Gradle 工程

> 此命令**不会**覆盖 `lib/`、`pubspec.yaml`、`test/`、`README.md` 等已有内容。
