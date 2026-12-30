#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#

# Modify default IP
sed -i 's/192.168.1.1/192.168.1.1/g' package/base-files/files/bin/config_generate
sed -i '/CONFIG_PACKAGE_glib2=y/d' .config
#echo 'CONFIG_FEED_atinout=y' >>.config
#echo 'CONFIG_PACKAGE_luci-app-atinout-mod=y' >>.config
rm -rf feeds/packages/net/mosdns
rm -rf feeds/packages/net/msd_lite
rm -rf feeds/packages/net/smartdns
rm -rf feeds/luci/applications/luci-app-mosdns
rm -rf feeds/luci/applications/luci-app-netdata
rm -rf feeds/packages/net/quectel-cm
rm -rf feeds/packages/quectel-cm
rm -rf feeds/packages/kernel/fibocom-qmi-wwan/
rm -rf feeds/packages/kernel/quectel-qmi-wwan/
./scripts/feeds update -a && rm -rf feeds/luci/applications/luci-app-mosdns
rm -rf feeds/packages/net/{alist,adguardhome,mosdns,xray*,v2ray*,v2ray*,sing*,smartdns}
rm -rf feeds/packages/utils/v2dat
./scripts/feeds install -a

# 保底纯净版: 二次精简, 剔除容器/Go/Ruby/蜂窝拨号/无关重包, 避免拖入 golang/rust/ruby host 工具链
STRIP_PKGS="
cgroupfs-mount containerd runc tini
ddns-go shellsync telegrambot
ruby ruby-bigdecimal ruby-date ruby-digest ruby-enc ruby-pstore ruby-psych ruby-stringio ruby-yaml libruby
chat comgt minicom modemmanager modemmanager-rpcd libmbim libqmi libqrtr-glib
luci-proto-mbim luci-proto-modemmanager luci-proto-xmm
umbim qmi-utils xmm-modem tom_modem qfirehose
kmod-qmi_wwan_f kmod-qmi_wwan_q kmod-qmi_wwan_s kmod-pcie_mhi
kmod-usb-net-cdc-mbim kmod-usb-net-sierrawireless kmod-usb-serial-option kmod-usb-serial-qualcomm
kmod-usb-serial-sierrawireless kmod-usb-serial-wwan kmod-usb-wdm kmod-wwan kmod-usb-net-huawei-cdc-ncm
appfilter microsocks wsdd2 ksmbd-server kmod-fs-ksmbd knot-resolver_dnstap tcping coremark
protobuf protobuf-lite dbus libdbus parted libparted btrfs-progs kmod-fs-btrfs smartmontools
nlbwmon luci-app-diskman fuse-utils kmod-fs-autofs4
"
for p in $STRIP_PKGS; do
  sed -i -E "s|^CONFIG_PACKAGE_${p}=y$|# CONFIG_PACKAGE_${p} is not set|" .config
done
sed -i 's|^CONFIG_RUBY_ENABLE_YJIT=y$|# CONFIG_RUBY_ENABLE_YJIT is not set|' .config
sed -i 's|^CONFIG_PACKAGE_tom_modem_EARLY_RETURN=y$|# CONFIG_PACKAGE_tom_modem_EARLY_RETURN is not set|' .config

