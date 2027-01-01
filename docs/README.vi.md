[English](../README.md) · [한국어](../README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Español (España)](README.es-ES.md) · [Español (Latinoamérica)](README.es-419.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md) · [Polski](README.pl.md) · **Tiếng Việt** · [ไทย](README.th.md) · [العربية](README.ar.md)

# Launcher ANANTA

Launcher không chính thức, chạy bản Windows của ANANTA bằng Wine trên máy Mac dùng chip Apple. Không liên quan đến NetEase Games hay Naked Rain.

**Game phát hành ngày 15 tháng 1 năm 2027 nên chưa ai biết game có chạy được không. Hiện đây chỉ là phần nền.**

## Cài đặt

Tải `AnantaLauncher.dmg` từ [Releases](https://github.com/SELCORE/ananta-launcher/releases) rồi kéo ứng dụng vào thư mục Ứng dụng. Ứng dụng chưa được Apple công chứng nên lần mở đầu tiên sẽ bị chặn: vào Cài đặt hệ thống > Quyền riêng tư & Bảo mật và nhấn "Vẫn mở". Cần chip Apple, macOS 14 trở lên và Rosetta 2.

## Tính năng

- Chuẩn bị công cụ chạy game (Silver Wine, khoảng 300 MB) và môi trường Windows, tự phục hồi khi bị gián đoạn.
- Chạy tệp cài đặt PC chính thức bạn chọn, mở và tắt launcher chính thức.
- Cho biết game đi kèm hệ thống chống gian lận nào dựa trên tên tệp. Chỉ xem, không can thiệp.
- Cài đặt Retina, Metal HUD, giới hạn khung hình, toàn màn hình, phím, tham số khởi động và nhật ký.
- Tải D3DMetal của Apple mà game DX12 cần, sau khi bạn đồng ý với giấy phép của Apple. Có thể chọn MetalFX, dò tia và Metal 4. Chưa được thử với ANANTA.
- Tự tải phiên bản mới và quay lại bản cũ nếu bản mới không mở được. Cũng hiển thị tin tức từ trang chính thức.
- 16 ngôn ngữ, giống như trong game.
- Video nền được tải từ trang chính thức ở lần mở đầu tiên, không nằm trong kho mã này.

## Những điều không làm

Không sửa tệp game, không tắt, đánh lừa hay né tránh hệ thống chống gian lận, không động đến thông tin đăng nhập. Nhà phát hành không hỗ trợ Mac nên tài khoản có thể bị khóa. Hãy dùng tài khoản bạn chấp nhận mất.

## Biên dịch

Cần có Xcode. Cấu trúc được mô tả trong [README tiếng Anh](../README.md).

```
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
./build-app.sh
./package.sh
```
