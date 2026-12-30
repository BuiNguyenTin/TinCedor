# <img src="docs/icon.png" alt="" width="44" align="center"> TinCedor

[English](README.md) · **Tiếng Việt**

**Tạo ảnh từ mã nguồn ngay trên macOS.** Dán một đoạn mã, chọn màu và sao chép ảnh vào slide, tài liệu hoặc bài viết. TinCedor có giao diện tiếng Anh, hoạt động ngoại tuyến và không yêu cầu tài khoản.

**[Tải TinCedor 1.3.1 cho Mac (.dmg)](https://github.com/BuiNguyenTin/TinCedor/releases/download/v1.3.1/TinCedor-1.3.1.dmg)** · macOS 14 Sonoma trở lên · Apple silicon và Intel

[Cài đặt](#install) · [Biên dịch từ mã nguồn](#build) · [Cách dùng](#usage) · [Phím tắt](#keys) · [Kiểm thử](#test) · [Cấu trúc mã nguồn](#source)

![Cửa sổ TinCedor với đoạn Swift ở giữa và bảng điều chỉnh màu sắc, kiểu chữ, khung ảnh bên phải](docs/editor.png)

*Bạn có thể sửa mã ngay trong khung xem trước. Thanh trên dùng để mở, dán và xuất mã. Bảng bên phải điều chỉnh giao diện. Thanh dưới cho biết số dòng, kích thước ảnh xuất và độ phóng đại khi xem.*

<a id="install"></a>
## Cài đặt trên macOS

1. Tải **[TinCedor-1.3.1.dmg](https://github.com/BuiNguyenTin/TinCedor/releases/download/v1.3.1/TinCedor-1.3.1.dmg)**. Bạn không cần cài Xcode. Nếu đang cập nhật, hãy lưu nội dung và thoát TinCedor trước.
2. Nhấp đúp vào tệp DMG trong **Tải về**. Trong cửa sổ vừa mở, kéo **TinCedor.app** vào **Applications (Ứng dụng)**. Chọn **Thay thế** nếu muốn cập nhật bản cũ.
3. Đợi sao chép xong, nhấn nút đẩy đĩa bên cạnh **TinCedor** trong Finder rồi mở **Ứng dụng → TinCedor**.

**Lần mở đầu tiên.** Bản này được ký cục bộ (ad hoc) và chưa được Apple công chứng. Nếu macOS không xác minh được nhà phát triển, hãy đọc [hướng dẫn của Apple](https://support.apple.com/vi-vn/guide/mac-help/mh40616/mac). Chỉ khi tin cậy nguồn tải, sau lần mở đầu tiên bạn có thể vào **Cài đặt hệ thống → Quyền riêng tư & Bảo mật** và chọn **Vẫn mở (Open Anyway)** cho TinCedor. Nếu macOS cảnh báo có phần mềm độc hại hoặc tệp bị hỏng, hãy dừng cài đặt và kiểm tra tệp.

<details>
<summary>Kiểm tra tệp tải về bằng SHA-256</summary>

Chạy lệnh sau trong Terminal và so sánh kết quả với mã SHA-256 trên [trang phát hành v1.3.1](https://github.com/BuiNguyenTin/TinCedor/releases/tag/v1.3.1). Nếu hai mã khác nhau, hãy bỏ tệp vừa tải.

```sh
shasum -a 256 ~/Downloads/TinCedor-1.3.1.dmg
```

</details>

<a id="build"></a>
## Biên dịch từ mã nguồn

Đích triển khai là **macOS 14 trở lên**. Bản 1.3.1 đã được kiểm thử trên Apple Silicon với Swift 6.4.4 và macOS SDK 27.3. Cần bộ công cụ dòng lệnh của Xcode hoặc Xcode có sẵn trình biên dịch Swift và SDK macOS. Để tạo tác vụ cho ứng dụng Phím tắt, hãy cài Xcode tại `/Applications/Xcode.app`.

```sh
git clone https://github.com/BuiNguyenTin/TinCedor.git
cd TinCedor

# Biên dịch cho kiến trúc của máy và ký cục bộ
./build.command

# Mở ứng dụng vừa tạo
open .build/TinCedor.app
```

Bạn có thể kéo `.build/TinCedor.app` vào thư mục **Ứng dụng** để dùng lâu dài. Trong Finder, nhấn `⌘⇧.` để hiện thư mục ẩn. Bản dựng được ký cục bộ (ad hoc), chưa được Apple công chứng.

Để tạo bộ cài dùng chung cho Mac Apple silicon và Intel, chạy [`./package-dmg.command`](package-dmg.command). Tập lệnh biên dịch cả hai kiến trúc, ký ứng dụng cục bộ, kiểm tra tệp đĩa và in mã SHA-256. Tệp tạo ra nằm tại `.build/TinCedor-1.3.1.dmg`.

**Nâng cấp từ TinCode** — Lưu nội dung đang sửa trước khi đóng bản cũ. Mở **TinCedor.app** có biểu tượng xanh ngọc sáng. Ở lần mở đầu tiên, TinCedor sẽ đọc lại thiết lập giao diện đã lưu. Nếu đã ghim bản cũ trên Dock, hãy thay bằng biểu tượng TinCedor.

Nếu tải mã nguồn bằng **Code → Download ZIP**, hãy giải nén và mở Terminal trong thư mục chứa `build.command`. Bỏ qua hai lệnh đầu. Nếu Terminal báo `Permission denied`, chạy `chmod +x build.command test.command package-dmg.command` rồi thử lại.

<a id="usage"></a>
## Tạo ảnh đầu tiên

1. Chọn biểu tượng thư mục để đọc mã nguồn UTF-8 hoặc **Paste Code** để thay toàn bộ ví dụ. Có thể kéo tệp vào vùng xem trước.
2. Bấm tên ngôn ngữ ở góc trái để tìm trong **192 bộ quy tắc tô màu**. Nếu nhận diện tự động chưa đúng, chọn ngôn ngữ thủ công. HTML nằm trong mục **HTML / XML**.
3. Chọn một trong **120 bảng màu** gồm 20 bảng gốc và 100 biến thể. Mở **Custom** để đổi riêng màu từ khóa, hàm, chuỗi và chú thích.
4. Chọn nền có sẵn, nền trong suốt hoặc **Choose Image**. Với ảnh riêng, dùng **Blur** và **Darken** để chữ dễ đọc hơn.
5. Chọn **Copy Image** để dán PNG ngay, hoặc bấm mũi tên cạnh **Export** để chọn định dạng và tỉ lệ.

### Thu phóng khung xem trước

Chụm hoặc tách hai ngón tay trên trackpad khi trỏ vào vùng xem trước để thu phóng từ 5% đến 400%. Mỗi lần bấm **−** hoặc **+** thay đổi 10 điểm phần trăm. Bấm số phần trăm để trở về 100%, hoặc **Fit** để xem vừa khung. Nếu muốn thay đổi cỡ chữ trong tệp xuất, hãy chỉnh ở **Typography**.

Nút thanh bên cạnh **Copy Image** giúp ẩn hoặc hiện bảng tùy chỉnh. **More Settings** chứa các tùy chọn tô sáng dòng, nút cửa sổ, tên tệp và đổ bóng.

![Ảnh PNG TinCedor xuất từ đoạn Swift chào người dùng bằng tiếng Anh](docs/example.png)

*Ảnh ví dụ dùng bảng Midnight, phông nền Sunset và tỉ lệ 2×. Khung rộng 860 px tạo ảnh rộng 1.720 px. Các nút phóng to và thu nhỏ ở thanh dưới chỉ thay đổi cách xem.*

Nếu muốn chạy ví dụ Swift trong một tệp riêng, thêm `import Foundation` ở đầu tệp để dùng `Calendar` và `Date`.

### Chú thích một đoạn mã trong bài giảng

Giả sử đoạn mã được trích từ dòng 40 của một tệp. Bật **Line numbers**, mở **More Settings** và đặt dòng bắt đầu là `40`. Nhập `41, 43-45` để làm nổi bật dòng 41 và các dòng từ 43 đến 45. Khi dòng dài tự ngắt, số ở lề vẫn khớp với dòng mã gốc. Trường tên tệp cạnh tên ngôn ngữ chỉ đổi tiêu đề trên ảnh.

### Chọn định dạng

Khi xuất PNG hoặc JPEG, **Resolution** hiển thị kích thước ảnh theo pixel ở tỉ lệ đang chọn (1× đến 4×). Riêng với JPEG, kéo thanh **Quality** để chỉnh chất lượng từ 40% đến 100%.

| Định dạng | Khi nào nên dùng | Lưu ý |
| --- | --- | --- |
| PNG | Đưa mã lên slide, README hoặc tài liệu | Hỗ trợ nền trong suốt và tỉ lệ 1× đến 4× |
| JPEG | Cần điều chỉnh dung lượng ảnh | Có thanh chất lượng, vùng trong suốt chuyển thành trắng |
| PDF | In tài liệu hoặc duyệt mã | Có thể chọn chữ, tự ngắt trang giữa các dòng, giữ màu và phông nền của khung |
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
| `⇧⌘E` | Xuất PDF mà không đổi định dạng đang chọn |
| `⌘−` / `⌘=` | Thu nhỏ / phóng to |
| `⌘1` | Kích thước thực |
| `⌥⌘I` | Ẩn hoặc hiện bảng tùy chỉnh |
| `⌘M` | Thu cửa sổ xuống Dock |
| `⌘0` | Thu phóng vừa khung xem trước |

### Tự động hóa với Apple Shortcuts

Sau khi mở bản dựng có hỗ trợ Phím tắt, tìm tác vụ **Create Code Image** của TinCedor. Thử nối ba tác vụ **Get Clipboard → Create Code Image → Save File**. Có thể truyền thêm tên ngôn ngữ như `swift`, `js`, `python`, `sql` và tên tệp. Kết quả là một ảnh PNG.

## Dữ liệu và giới hạn

- Ứng dụng chỉ nạp quy tắc cú pháp khi cần. Khi thu phóng hoặc đổi hiệu ứng của khung, TinCedor dùng lại phần chữ đã dàn trang. Ảnh nền được thu nhỏ để xem trước.
- TinCedor tô màu tại máy và không thực thi đoạn mã bạn nhập. Ứng dụng ghi nhớ giao diện. Dùng `⌘S` để lưu mã đang sửa. Ảnh nền riêng chỉ được giữ trong phiên hiện tại.
- Mỗi đoạn có tối đa 60.000 đơn vị UTF-16 và 2.000 dòng. Ảnh PNG và JPEG xuất tối đa 48 triệu điểm ảnh, chiều rộng tối đa 24.000 px và chiều cao tối đa 32.000 px.
- Kiểm tra khóa API và dữ liệu cá nhân trong đoạn mã trước khi chia sẻ ảnh.

<a id="test"></a>
## Kiểm thử

```sh
# Dựng lại ứng dụng và chạy kiểm thử
./test.command

# Xem hai ảnh giao diện và các tệp xuất mẫu
open .build/check
```

Bộ kiểm thử kiểm tra văn bản và ngắt trang PDF, thao tác thu phóng liên tiếp, cách tính cử chỉ trackpad, việc nạp 192 bộ quy tắc, tính khác biệt của 120 bảng màu, kích thước ảnh 1× đến 4×, nền trong suốt, làm mờ ảnh, ngắt dòng, xử lý HTML và khả năng giữ tiếng Việt cùng emoji khi đọc lại RTF. Phần Phím tắt kiểm tra hàm tạo PNG. Việc chạy trọn quy trình trong ứng dụng Phím tắt cần được kiểm tra riêng.

<a id="source"></a>
## Cấu trúc mã nguồn

| Thành phần | Vai trò |
| --- | --- |
| [main.swift](Sources/main.swift) | Khởi tạo cửa sổ, menu macOS và phím tắt |
| [Interface.swift](Sources/Interface.swift), [Controls.swift](Sources/Controls.swift) | Thanh công cụ, bảng chỉnh giao diện và tùy chọn xuất |
| [Studio.swift](Sources/Studio.swift), [Canvas.swift](Sources/Canvas.swift) | Quản lý tài liệu, bảng nhớ tạm và trình soạn thảo |
| [Syntax.swift](Sources/Syntax.swift) | Chạy Highlight.js trong JavaScriptCore và ánh xạ từng nhóm cú pháp sang màu |
| [Style.swift](Sources/Style.swift), [Artwork.swift](Sources/Artwork.swift), [Photo.swift](Sources/Photo.swift) | Bảng màu, nền vector và xử lý ảnh riêng |
| [Render.swift](Sources/Render.swift) | Dàn dòng và xuất PNG, JPEG, PDF, HTML, RTF |
| [Shortcuts.swift](Sources/Shortcuts.swift) | Khai báo tác vụ tạo PNG cho Apple Shortcuts |
| [Tools/Pack.swift](Tools/Pack.swift) | Nén và lập chỉ mục để nạp từng bộ quy tắc cú pháp khi cần |
| [Tools/Icon.swift](Tools/Icon.swift) | Vẽ biểu tượng và tạo tệp ICNS |
| [Tests/main.swift](Tests/main.swift) | Các kiểm thử tự động |

Xem thêm [hướng dẫn tiếng Anh đi kèm ứng dụng](Resources/Help.txt).

## Thư viện bên thứ ba

TinCedor đóng gói [Highlight.js](https://github.com/highlightjs/highlight.js) 11.11.1 để tô màu ngoại tuyến. Tệp [highlight.min.js](Resources/highlight.min.js) được lấy từ [Highlightr](https://github.com/raspu/Highlightr/blob/master/src/assets/highlighter/highlight.min.js), với mã Git blob `cca4de28fb36660e235d193dfee000932d342db4`. Xem [giấy phép BSD 3-Clause của Highlight.js](Resources/LICENSE-highlight.txt).
