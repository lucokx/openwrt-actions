#!/bin/bash
# diy-part1.sh — 更新 feeds 之前执行
# 用于添加第三方软件源 (feed) 与独立插件仓库

# ============ 第三方插件源: ImmortalWrt / lede 独有插件 ============
# 优先级规则 (官方 scripts/feeds 的 lookup_package 按文件顺序查找, 先出现者优先):
#   官方源 → ImmortalWrt 源 → lede 系源
# 即"非必要以官方源码优先"。同名包自动取优先级高的源版本, 例如:
#   luci-base 等基础包 → 官方版本
#   passwall/homeproxy/openclash/diskman → ImmortalWrt 版本
#   ssr-plus/design/argon/carbon → lede 系 (ken) 版本
sed -i '/immortalwrt\/luci/d;/immortalwrt\/packages/d;/kenzok8/d;/Lienol\/openwrt-package/d' feeds.conf.default 2>/dev/null || true

# --- ImmortalWrt 官方源 (排在官方源之后) ---
# immortalwrt_luci: ImmortalWrt 独有应用 (passwall/homeproxy/openclash/diskman/frpc/xfrpc 等 171 个)
echo 'src-git immortalwrt_luci https://github.com/immortalwrt/luci;master' >> feeds.conf.default
# immortalwrt_pkg: ImmortalWrt 独有软件包 (xray/sing-box 等依赖内核)
echo 'src-git immortalwrt_pkg https://github.com/immortalwrt/packages;master' >> feeds.conf.default

# --- lede 系源 (排在 ImmortalWrt 源之后) ---
# ken: lede 独有插件合集 65+ (design/argon/carbon 主题、lucky/istorex/ddns-go/wechatpush 等)
echo 'src-git ken https://github.com/kenzok8/openwrt-packages;master' >> feeds.conf.default
# small: lede helloworld 全家桶 (ssr-plus + xray/sing-box/mihomo 等代理内核)
echo 'src-git small https://github.com/kenzok8/small;master' >> feeds.conf.default
# lienol: Lienol 插件 (与 small/ImmortalWrt 有少量同名包, 排最后故优先级最低)
echo 'src-git lienol https://github.com/Lienol/openwrt-package;main' >> feeds.conf.default

# ============ 独立主题仓库 (clone 进 package/, 只预置不启用) ============
# aurora 主题: eamonxg 版 (663 star, 2026-12 仍在更新, 适配新版 LuCI)
# 已在 .config 启用并设为默认主题 (diy-part2.sh 切换 mediaurlbase)
git clone -b master --depth 1 https://github.com/eamonxg/luci-theme-aurora package/luci-theme-aurora
# footstrap 主题: VizzleTF 版 (368 star, 2026-12 仍在更新)
# 作者明确支持 25.12/apk; Makefile 用 git 派生版本号 (无硬编码版本, 无 apk 格式风险)
# 整仓 clone 到 package/footstrap (包本体在子目录 luci-theme-footstrap/, 构建脚本依赖仓库内文件)
git clone -b main --depth 1 https://github.com/VizzleTF/luci-theme-footstrap package/footstrap

# ============ Design 主题改由 ken feed 提供 ============
# 原手动 clone 的 0x676e67 仓库版本号格式 (5.8.0-20240106) 被 25.12 的 apk 打包器
# 拒绝 (run#12 Error 99), kenzok8 合集持续适配官方新版, 故删除手动 clone 改用 feed。
# ken 内版本号格式问题的统一修正见 diy-part2.sh。
# .config 中 luci-theme-design / luci-app-design-config 选项保持不变, 无需修改。
