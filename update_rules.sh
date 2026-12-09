#!/bin/bash

# 1. 下载远程最新规则文件
URL="https://johnshall.github.io/Shadowrocket-ADBlock-Rules-Forever/sr_top500_whitelist_ad.conf"
curl -sL "$URL" -o temp.conf

# 2. 强制把 skip-proxy 和 bypass-tun 里的 172.16.0.0/12 替换为精准排除后的网段
sed -i 's/172.16.0.0\/12/172.16.0.0\/14,172.20.0.0\/15,172.24.0.0\/13/g' temp.conf

# 3. 定义你需要强行置顶插入的自定义规则（\n 用于换行）
#    ⚠️ 只在 [Rule] 之后插入，优先级最高；改动只改这一个变量即可
MY_RULES="IP-CIDR,172.22.11.0/24,PROXY\nIP-CIDR,172.23.11.0/24,PROXY\nDOMAIN-SUFFIX,dameng.com,Direct\nDOMAIN-SUFFIX,yljlmi.win,Direct\n# ===== 银行/支付类：强制直连（2026-12-09）=====\nDOMAIN-SUFFIX,icbc.com.cn,Direct\nDOMAIN-SUFFIX,icbc-ltd.com,Direct\nDOMAIN-SUFFIX,ccb.com,Direct\nDOMAIN-SUFFIX,ccb.cn,Direct\nDOMAIN-SUFFIX,abchina.com,Direct\nDOMAIN-SUFFIX,abchina.com.cn,Direct\nDOMAIN-SUFFIX,boc.cn,Direct\nDOMAIN-SUFFIX,bankofchina.com,Direct\nDOMAIN-SUFFIX,bankcomm.com,Direct\nDOMAIN-SUFFIX,cmbchina.com,Direct\nDOMAIN-SUFFIX,cmbimg.com,Direct\nDOMAIN-SUFFIX,citicbank.com,Direct\nDOMAIN-SUFFIX,ecitic.com,Direct\nDOMAIN-SUFFIX,spdb.com.cn,Direct\nDOMAIN-SUFFIX,spdbccc.com.cn,Direct\nDOMAIN-SUFFIX,cmbc.com.cn,Direct\nDOMAIN-SUFFIX,cib.com.cn,Direct\nDOMAIN-SUFFIX,cebbank.com,Direct\nDOMAIN-SUFFIX,pingan.com,Direct\nDOMAIN-SUFFIX,pingan.com.cn,Direct\nDOMAIN-SUFFIX,pab.com.cn,Direct\nDOMAIN-SUFFIX,psbc.com,Direct\nDOMAIN-SUFFIX,cgbchina.com.cn,Direct\nDOMAIN-SUFFIX,hxb.com.cn,Direct\nDOMAIN-SUFFIX,bankofshanghai.com,Direct\nDOMAIN-SUFFIX,bankofbeijing.com.cn,Direct\nDOMAIN-SUFFIX,unionpay.com,Direct\nDOMAIN-SUFFIX,unionpayintl.com,Direct\nDOMAIN-SUFFIX,95516.com,Direct\nDOMAIN-SUFFIX,alipay.com,Direct\nDOMAIN-SUFFIX,alipayobjects.com,Direct\nDOMAIN-SUFFIX,tenpay.com,Direct"

# 4. 使用 sed 匹配 [Rule] 标签，并在其下一行插入自定义规则
#    这里兼容了不同系统换行符的问题
sed -i "/\[Rule\]/a $MY_RULES" temp.conf

# 5. 覆盖写入到你的 shadow.conf
mv temp.conf shadow.conf

# 5b. 追加 [Host] 段：dameng.com 及其子域用公司 DNS 解析（仅 aTrust 隧道内可达）
if grep -q '^\[Host\]' shadow.conf; then
  sed -i '/^\[Host\]/a dameng.com = server:10.30.11.251\n*.dameng.com = server:10.30.11.251' shadow.conf
else
  printf '\n[Host]\ndameng.com = server:10.30.11.251\n*.dameng.com = server:10.30.11.251\n' >> shadow.conf
fi

echo "规则同步并修改完成！"

# 6. 在推送到 GitHub 后，通知 jsDelivr 刷新该文件的缓存
curl -s "https://purge.jsdelivr.net/gh/jllioo0/clash@main/shadow.conf"
