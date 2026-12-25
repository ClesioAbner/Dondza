# Pacotes alterados

## pdfium_dart 0.4.5

Cópia do pacote [pdfium_dart](https://pub.dev/packages/pdfium_dart) (licença
MIT, em `pdfium_dart/LICENSE`), usada pelo `pdfrx_engine` para ler o texto dos
PDF (etapa 5, Estudar).

A única mudança está em `pdfium_dart/hook/build.dart`: o hook só compila e
junta o PDFium quando o alvo é Android. Sem ela, o `flutter test` no Windows
tenta compilar uma biblioteca em C e falha sem o Visual Studio.

Para tirar esta cópia: apagar `dependency_overrides` no `pubspec.yaml` (depois
de instalar o Visual Studio com C++, ou a correr os testes em Linux).
