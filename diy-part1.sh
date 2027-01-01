#!/bin/bash
# diy-part1.sh — 更新 feeds 之前执行
# 用于添加第三方软件源 (feed)

# 示例: 添加 Lean 的额外插件源
# sed -i '$a src-git kenzo https://github.com/kenzok8/openwrt-packages' feeds.conf.default
# sed -i '$a src-git helloword https://github.com/fw876/helloworld' feeds.conf.default

# 示例: 添加 ImmortalWrt 插件源
# echo 'src-gitimmortalwrt https://github.com/immortalwrt/packages' >> feeds.conf.default

# ============ Design 主题 (设为默认主题) ============
# 主题本体 (main 分支), 编译进固件后在 /www/luci-static/design
git clone -b main --depth 1 https://github.com/0x676e67/luci-theme-design package/luci-theme-design
# 主题图形化配置器 (master 分支): LuCI 里可改配色/背景/透明度等
git clone -b master --depth 1 https://github.com/0x676e67/luci-app-design-config package/luci-app-design-config
# 默认主题切换在 diy-part2.sh 中完成 (改 luci-base 的 mediaurlbase)
