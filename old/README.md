# Hướng dẫn cũ và phần mềm ngừng phát triển

Các hướng dẫn dưới đây được lưu lại để tham khảo. Neofetch và IBus-Bamboo đã ngừng phát triển; nên cân nhắc phần mềm thay thế và kiểm tra nguồn gói trước khi cài đặt.

## Cài đặt Neofetch (ngừng phát triển)

Neofetch là công cụ dòng lệnh viết bằng Bash để hiển thị thông tin hệ thống. Công cụ này từng được dùng trên Linux, macOS và Windows.

Debian/Ubuntu:

```sh
sudo apt update
sudo apt install neofetch
```

Fedora/RHEL:

```sh
sudo dnf makecache --refresh
#sudo yum install epel-release
sudo dnf -y install neofetch
```

<p align="center">
  <img src="../images/neofetch.png">
</p>

## Bộ gõ tiếng Việt - IBus-Bamboo (ngừng phát triển)

### Cài đặt cho Ubuntu

```sh
sudo add-apt-repository ppa:bamboo-engine/ibus-bamboo
sudo apt-get update
sudo apt-get install ibus ibus-bamboo --install-recommends
ibus restart
# Đặt ibus-bamboo làm bộ gõ mặc định
env DCONF_PROFILE=ibus dconf write /desktop/ibus/general/preload-engines "['BambooUs', 'Bamboo']" && gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'us'), ('ibus', 'Bamboo')]"
```

### Cài đặt từ mã nguồn

Cài đặt các gói phụ thuộc:

- make
- golang
- libgtk-3-dev
- libx11-dev
- libxtst-dev

```sh
# Debian/Ubuntu:
sudo apt-get install make golang libx11-dev libxtst-dev libgtk-3-dev

# Fedora, CentOS,...
sudo yum install make go libX11-devel libXtst-devel gtk3-devel

# openSUSE Tumbleweed
sudo zypper install make go libX11-devel libXtst-devel gtk3-devel
```

Tải repository Bamboo:

```sh
wget https://github.com/BambooEngine/ibus-bamboo/archive/master.zip -O ibus-bamboo.zip
unzip ibus-bamboo.zip

# Hoặc clone từ GitHub:
git clone https://github.com/BambooEngine/ibus-bamboo.git
```

Build và cài đặt:

```sh
cd ibus-bamboo
sudo make install

# Khởi động lại IBus
ibus restart
```

Gỡ cài đặt:

```sh
sudo make uninstall
ibus restart
```

### Cài đặt từ OpenBuildService

[![OpenBuildService](../images/obs.png)](https://software.opensuse.org//download.html?project=home%3Alamlng&package=ibus-bamboo)

### Hướng dẫn sử dụng

Sau khi cài đặt xong, khởi động lại IBus:

```sh
ibus restart
```

Đặt IBus-Bamboo làm bộ gõ mặc định cho Ubuntu và Fedora:

- Dùng lệnh:

  ```sh
  env DCONF_PROFILE=ibus dconf write /desktop/ibus/general/preload-engines "['BambooUs', 'Bamboo']" && gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'us'), ('ibus', 'Bamboo')]"
  ```

- Trong GNOME, vào `Settings` -> `Keyboard` -> `Input Source` -> `Add Input Source`. Kéo xuống cuối, chọn `More`, tìm `Vietnamese`, chọn layout muốn dùng rồi nhấn `Add`.

  <p align="center">
    <img src="../images/add-keyboard-layout.png">
  </p>

  <p align="center">
    <img src="../images/add-keyboard-layout_1.png">
  </p>

Mặc định, dùng `Super` + `Space` để chuyển đổi ngôn ngữ.

Ảnh minh họa thiết lập phím tắt:

<p align="center">
  <img src="../images/add-keyboard-layout-shortcut.png">
</p>

Nguồn: https://github.com/BambooEngine/ibus-bamboo/blob/master/README.md
