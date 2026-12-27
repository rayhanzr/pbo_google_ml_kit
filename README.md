# pbo_google_ml_kit

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Materi PBO yang Diimplementasikan

- **Class & Object:** MlImage dan MlAnalysisResult membungkus data.
- **Enkapsulasi:** State dan data aksesnya dikendalikan melalui objek.
- **Inheritance:** TextProcessor mewarisi MlProcessorBase.
- **Polimorfisme:** AnalysisService menangangi kontrak MlProcessor secara dinamis.
- **Abstraksi:** MlProcessor menjadi kontrak pemrosesan ML.
- **Interface:** MlProcessor digunakan sebagai interface Dart.
- **Composition:** AnalysisService memiliki instance MlProcessor.
- **Collection:** history dan Map konsep menyimpan banyak data.
- **Exception handling:** catch digunakan untuk kesalahan pemrosesan dan input.
