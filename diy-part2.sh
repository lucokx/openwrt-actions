#!/bin/bash
# diy-part2.sh — 更新 feeds 之后、编译之前执行
# 用于修改默认设置、添加单独插件仓库

# 修改默认 LAN IP (示例: 192.168.2.1)
# sed -i 's/192.168.1.1/192.168.2.1/g' package/base-files/files/bin/config_generate

# 修改主机名 (如不需要可保持注释,推荐用 files/etc/config/system 预置)
# sed -i 's/OpenWrt/My-Router/g' package/base-files/files/bin/config_generate

# ============ 默认语言改为简体中文 ============
# 前提: .config 中已启用 CONFIG_LUCI_LANG_zh_Hans=y (中文语言包)
# 方法: 编译前修改 luci-base 包的默认配置,固件开箱即为中文
LUCI_MAIN_CONF="feeds/luci/modules/luci-base/root/etc/config/luci"
if [ -f "$LUCI_MAIN_CONF" ]; then
    sed -i "s/option lang 'auto'/option lang 'zh_hans'/" "$LUCI_MAIN_CONF"
    # 默认主题切换为 Design (主题由 diy-part1.sh clone 进 package/)
    sed -i "s#option mediaurlbase '/luci-static/bootstrap'#option mediaurlbase '/luci-static/design'#" "$LUCI_MAIN_CONF"
    echo "LuCI default language set to zh_hans, default theme set to design"
else
    echo "WARN: luci-base config not found, language/theme not changed"
fi

# ============ FullCone NAT: 打 sonic fullcone 内核补丁 ============
# 官方 OpenWrt 的 firewall4 (nftables) 原生不支持 fullcone,
# 此补丁基于 SONiC 方案修改 nft_masq,支持 6.12 内核 (25.12 默认内核)
# 开关通过 files/etc/config/firewall 中的 defaults.fullcone 和 wan.fullcone 控制
FULLCONE_SCRIPT_URL="https://raw.githubusercontent.com/mufeng05/openwrt-sonic-fullcone/master/add_sonic_fullcone.sh"
if curl -sSL --fail "$FULLCONE_SCRIPT_URL" -o /tmp/add_sonic_fullcone.sh; then
    bash /tmp/add_sonic_fullcone.sh && echo "sonic fullcone patch applied"
else
    echo "WARN: failed to download fullcone patch script, firmware will use symmetric NAT"
fi

# ============ 默认时区/主机名 ============
# 通过仓库根目录 files/etc/config/system 预置 (Asia/Shanghai + CST-8),
# 编译时 workflow 会把 files/ 整体覆盖进固件,见该文件注释

# 添加单个第三方插件 (clone 进 package 目录)
# git clone https://github.com/xxx/luci-app-xxx package/luci-app-xxx
