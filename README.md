# OpenWrt GitHub Actions 云编译模板

参考 P3TERX/Actions-OpenWrt 整理,文件说明:

| 文件 | 作用 |
|---|---|
| `.github/workflows/build-openwrt.yml` | 主 workflow,控制整个编译流程 |
| `.config` | 固件配置(目标机型 + 插件),核心文件 |
| `diy-part1.sh` | feeds 更新前执行:加第三方软件源 |
| `diy-part2.sh` | feeds 更新后执行:默认中文语言、FullCone 内核补丁、加单独插件 |
| `files/etc/config/system` | 预置出厂默认:时区 Asia/Shanghai、NTP 国内服务器 |
| `files/etc/config/firewall` | 预置防火墙:默认开启 FullCone NAT |

## 当前固件特性

- 源码: OpenWrt 官方 `openwrt-25.12` 分支 (自动跟随 25.12.x 补丁)
- 平台: x86_64 通用,squashfs + ext4 双格式镜像,根分区 1600MB
- Web 界面: **nginx 替代 uhttpd** (luci-ssl-nginx,自动带 HTTPS)
- 默认中文界面 + Design 主题 (含图形化配置器) + Asia/Shanghai 时区 + 国内 NTP
- **FullCone NAT 默认开启** (sonic 内核补丁方案,编译时自动应用)
- 集成: Docker、AdGuardHome、Samba4、UPnP、DDNS、WireGuard、SQM、WOL、ttyd
- 注意: 25.12 包管理器已由 opkg 改为 apk

## 使用步骤

1. GitHub 新建仓库(可用 P3TERX/Actions-OpenWrt 模板,也可把本目录全部文件推上去)
2. Settings → Actions → General → 允许所有 Actions
3. 修改 `build-openwrt.yml` 顶部 env:`REPO_URL`(源码)、`REPO_BRANCH`(分支)
4. 用本地 menuconfig 或抄同型号仓库生成 `.config` 并覆盖
5. Actions 页面 → Build OpenWrt → Run workflow
6. 完成后从本次运行的 Artifacts 或 Releases 下载固件

## 常用源码仓库

- Lean: https://github.com/coolsnowwolf/lede (master)
- ImmortalWrt: https://github.com/immortalwrt/immortalwrt (master / v24.10.x)
- OpenWrt 官方: https://github.com/openwrt/openwrt (v24.10.x)

## 下次使用速查清单

**推送编译（3 步）**
1. GitHub 新建空仓库 → 本地: `cd openwrt-actions && git init && git add -A && git commit -m init`
2. `git remote add origin https://github.com/<你>/<仓库>.git && git push -u origin main`
3. Actions 页 → Build OpenWrt → Run workflow → 2~4 小时后取 Artifacts/Releases

**改配置必看**
- 换插件: 只改 `.config` (加 `CONFIG_PACKAGE_xxx=y`),defconfig 自动补依赖
- 换机型/源码: 改 workflow 顶部 `REPO_URL` / `REPO_BRANCH`
- 改默认 IP/加文件: 放 `files/` 目录,编译时整体覆盖进固件
- 换默认主题: diy-part2.sh 里改 mediaurlbase 路径 + diy-part1.sh 换 clone 地址

**常用命令**
- 固件下载后解压: `gunzip *.img.gz`
- VirtualBox 转 vdi: `VBoxManage convertfromraw xxx.img xxx.vdi`
- VMware 转 vmdk: `qemu-img convert -f raw -O vmdk xxx.img xxx.vmdk`
- 默认地址 192.168.1.1, root 无密码

## 注意事项

- 公开仓库可用存储约 120G,私有仓库仅 50G,大配置容易爆盘
- 一次完整编译约 2~4 小时,免费额度够用但别频繁触发
- 想云 menuconfig:运行时把 inputs.ssh 填 true,连接 tmate 后 `cd openwrt && make menuconfig`
- 报错先看 "Compile firmware" 日志末尾,`make -j1 V=s` 的详细输出会打出来
- 换了别的源码分支后,注意 FullCone 补丁脚本支持的内核版本范围 (6.6/6.12/6.18)
