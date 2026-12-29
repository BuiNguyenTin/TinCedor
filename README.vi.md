# TinCode

[English](README.md) · **Tiếng Việt**

**Tạo ảnh từ mã nguồn ngay trên macOS.** Dán một đoạn mã, chọn màu và sao chép ảnh vào slide, tài liệu hoặc bài viết. TinCode có giao diện tiếng Anh, hoạt động ngoại tuyến và không yêu cầu tài khoản.

[Biên dịch](#build) · [Cách dùng](#usage) · [Phím tắt](#keys) · [Kiểm thử](#test) · [Cấu trúc mã nguồn](#source)

![Cửa sổ TinCode với đoạn Swift ở giữa và bảng điều chỉnh màu sắc, kiểu chữ, khung ảnh bên phải](docs/editor.png)

*Bạn có thể sửa mã ngay trong khung xem trước. Thanh trên dùng để mở, dán và xuất mã. Bảng bên phải điều chỉnh giao diện. Thanh dưới cho biết số dòng, kích thước ảnh xuất và độ phóng đại khi xem.*

<a id="build"></a>
## Biên dịch và mở ứng dụng

Đích triển khai là **macOS 14 trở lên**. Bản 1.1 đã được kiểm thử trên Apple Silicon với Swift 6.4.4 và macOS SDK 27.3. Cần bộ công cụ dòng lệnh của Xcode hoặc Xcode có sẵn trình biên dịch Swift và SDK macOS. Để tạo tác vụ cho ứng dụng Phím tắt, hãy cài Xcode tại `/Applications/Xcode.app`.

```sh
git clone https://github.com/BuiNguyenTin/TinCode.git
cd TinCode

# Biên dịch cho kiến trúc của máy và ký cục bộ
./build.command

# Mở ứng dụng vừa tạo
open .build/TinCode.app
```

Bạn có thể kéo `.build/TinCode.app` vào thư mục **Ứng dụng** để dùng lâu dài. Trong Finder, nhấn `⌘⇧.` để hiện thư mục ẩn. Bản dựng được ký cục bộ (ad hoc), chưa được Apple công chứng.

Nếu tải mã nguồn bằng **Code → Download ZIP**, hãy giải nén và mở Terminal trong thư mục chứa `build.command`. Bỏ qua hai lệnh đầu. Nếu Terminal báo `Permission denied`, chạy `chmod +x build.command test.command` rồi thử lại.

<a id="usage"></a>
## Tạo ảnh đầu tiên

1. Chọn **Open File** để đọc mã nguồn UTF-8 hoặc **Paste Code** để thay toàn bộ ví dụ. Có thể kéo tệp vào vùng xem trước.
2. Bấm tên ngôn ngữ ở góc trái để tìm trong **192 bộ quy tắc tô màu**. Nếu nhận diện tự động chưa đúng, chọn ngôn ngữ thủ công. HTML nằm trong mục **HTML / XML**.
3. Chọn một trong **120 bảng màu** gồm 20 bảng gốc và 100 biến thể. Mở **Custom** để đổi riêng màu từ khóa, hàm, chuỗi và chú thích.
4. Chọn nền có sẵn, nền trong suốt hoặc **Choose Image**. Với ảnh riêng, dùng **Blur** và **Darken** để chữ dễ đọc hơn.
5. Chọn **Copy Image** để dán PNG ngay, hoặc bấm mũi tên cạnh **Export** để chọn định dạng và tỉ lệ.

![Ảnh PNG TinCode xuất từ đoạn Swift chào người dùng bằng tiếng Anh](docs/example.png)

*Ảnh ví dụ dùng bảng Midnight, phông nền Sunset và tỉ lệ 2×. Khung rộng 860 px tạo ảnh rộng 1.720 px. Các nút phóng to và thu nhỏ ở thanh dưới chỉ thay đổi cách xem.*

Nếu muốn chạy ví dụ Swift trong một tệp riêng, thêm `import Foundation` ở đầu tệp để dùng `Calendar` và `Date`.

### Chú thích một đoạn mã trong bài giảng

Giả sử đoạn mã được trích từ dòng 40 của một tệp. Bật **Line numbers**, mở **Line Settings** và đặt dòng bắt đầu là `40`. Nhập `41, 43-45` để làm nổi bật dòng 41 và các dòng từ 43 đến 45. Khi dòng dài tự ngắt, số ở lề vẫn khớp với dòng mã gốc. Trường tên tệp cạnh tên ngôn ngữ chỉ đổi tiêu đề trên ảnh.

### Chọn định dạng

| Định dạng | Khi nào nên dùng | Lưu ý |
| --- | --- | --- |
| PNG | Đưa mã lên slide, README hoặc tài liệu | Hỗ trợ nền trong suốt và tỉ lệ 1× đến 4× |
| JPEG | Cần điều chỉnh dung lượng ảnh | Có thanh chất lượng, vùng trong suốt chuyển thành trắng |
| HTML | Đăng mã có thể chọn và sao chép | CSS nhúng trong tệp, dùng màu nền đơn giản và không nhúng ảnh riêng |
| RTF | Tiếp tục chỉnh văn bản trong Word, Pages hoặc Keynote | Giữ màu cú pháp, cách hiển thị nền tùy ứng dụng đọc |

<a id="keys"></a>
## Phím tắt

| Tổ hợp | Tác vụ |
| --- | --- |
| `⌘N` / `⌘O` | Tạo đoạn mới / mở tệp |
| `⌘V` / `⇧⌘V` | Dán tại con trỏ / thay toàn bộ mã và nhận diện ngôn ngữ |
| `⌘S` | Lưu bản sao mã nguồn |
| `⇧⌘C` | Sao chép ảnh PNG |
| `⇧⌘R` / `⇧⌘H` | Sao chép RTF / HTML |
| `⌘E` | Xuất tệp với thiết lập hiện tại |
| `⌘0` | Thu phóng vừa khung xem trước |

### Tự động hóa với Apple Shortcuts

Sau khi mở bản dựng có hỗ trợ Phím tắt, tìm tác vụ **Create Code Image** của TinCode. Thử nối ba tác vụ **Get Clipboard → Create Code Image → Save File**. Có thể truyền thêm tên ngôn ngữ như `swift`, `js`, `python`, `sql` và tên tệp. Kết quả là một ảnh PNG.

## Dữ liệu và giới hạn

- TinCode tô màu tại máy và không thực thi đoạn mã bạn nhập. Ứng dụng ghi nhớ giao diện. Dùng `⌘S` để lưu mã đang sửa. Ảnh nền riêng chỉ được giữ trong phiên hiện tại.
- Mỗi đoạn có tối đa 60.000 đơn vị UTF-16 và 2.000 dòng. Ảnh xuất tối đa 48 triệu điểm ảnh, chiều rộng tối đa 24.000 px và chiều cao tối đa 32.000 px.
- Kiểm tra khóa API và dữ liệu cá nhân trong đoạn mã trước khi chia sẻ ảnh.

<a id="test"></a>
## Kiểm thử

```sh
# Dựng lại ứng dụng và chạy kiểm thử
./test.command

# Xem hai ảnh giao diện và các tệp xuất mẫu
open .build/check
```

Bộ kiểm thử kiểm tra việc nạp 192 bộ quy tắc, tính khác biệt của 120 bảng màu, kích thước ảnh 1× đến 4×, nền trong suốt, làm mờ ảnh, ngắt dòng, xử lý HTML và khả năng giữ tiếng Việt cùng emoji khi đọc lại RTF. Phần Phím tắt kiểm tra hàm tạo PNG. Việc chạy trọn quy trình trong ứng dụng Phím tắt cần được kiểm tra riêng.

<a id="source"></a>
## Cấu trúc mã nguồn

| Thành phần | Vai trò |
| --- | --- |
| [main.swift](Sources/main.swift) | Khởi tạo cửa sổ, menu macOS và phím tắt |
| [Interface.swift](Sources/Interface.swift), [Controls.swift](Sources/Controls.swift) | Thanh công cụ, bảng chỉnh giao diện và tùy chọn xuất |
| [Studio.swift](Sources/Studio.swift), [Canvas.swift](Sources/Canvas.swift) | Quản lý tài liệu, bảng nhớ tạm và trình soạn thảo |
| [Syntax.swift](Sources/Syntax.swift) | Chạy Highlight.js trong JavaScriptCore và ánh xạ từng nhóm cú pháp sang màu |
| [Style.swift](Sources/Style.swift), [Artwork.swift](Sources/Artwork.swift), [Photo.swift](Sources/Photo.swift) | Bảng màu, nền vector và xử lý ảnh riêng |
| [Render.swift](Sources/Render.swift) | Dàn dòng và xuất PNG, JPEG, HTML, RTF |
| [Shortcuts.swift](Sources/Shortcuts.swift) | Khai báo tác vụ tạo PNG cho Apple Shortcuts |
| [Tools/Icon.swift](Tools/Icon.swift) | Vẽ biểu tượng và tạo tệp ICNS |
| [Tests/main.swift](Tests/main.swift) | Các kiểm thử tự động |

Xem thêm [hướng dẫn tiếng Anh đi kèm ứng dụng](Resources/Help.txt).

## Thư viện bên thứ ba

TinCode đóng gói [Highlight.js](https://github.com/highlightjs/highlight.js) 11.11.1 để tô màu ngoại tuyến. Tệp [highlight.min.js](Resources/highlight.min.js) được lấy từ [Highlightr](https://github.com/raspu/Highlightr/blob/master/src/assets/highlighter/highlight.min.js), với mã Git blob `cca4de28fb36660e235d193dfee000932d342db4`. Xem [giấy phép BSD 3-Clause của Highlight.js](Resources/LICENSE-highlight.txt).
