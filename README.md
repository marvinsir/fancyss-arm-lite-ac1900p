[简体中文](README.md) · [English](README.en.md) · [日本語](README.ja.md) · [Wiki](https://github.com/marvinsir/fancyss-arm-lite-ac1900p/wiki)

# FancySS ARM Lite 3.7.1 · RT-AC1900P 兼容补丁 R1

在一台华硕 RT-AC1900P 上，节点测速正常，启动时却反复出现「代理通道连通性检测失败」。排查时发现，Xray 已经停止、代理端口没有监听，指定 SOCKS5 的系统 curl 依然直接访问了目标网站。

这份社区补丁保留 FancySS 原来的启动核验，用独立的静态 curl 完成代理请求。感谢 [FancySS](https://github.com/hq450/fancyss) 和 [static-curl](https://github.com/stunnel/static-curl) 的维护者。相关讨论见 [#33587](https://github.com/hq450/fancyss/issues/33587)。

## 哪些机器适合尝试

目前只有一台 **RT-AC1900P / kc 梅林 386.2_0 / 2.6.36.4brcmarm / armv7l** 反馈安装后可用。没有确认其他机型、其他固件或长期稳定性。请勿用于 HND、ARM64 或 380 平台。

先关闭插件，确认 23456 没有监听，再执行以下命令。只连接回环地址，不会向外站发送请求。

```sh
ls -l /koolshare/bin/curl-fancyss
netstat -lnt | grep ':23456 '
env -i /usr/sbin/curl -q -v --socks5-hostname 127.0.0.1:23456 --noproxy '' --connect-timeout 3 --max-time 5 -I https://127.0.0.1:2/
```

如果 curl-fancyss 指向 /usr/sbin/curl，且第一条 Trying 尝试端口 2，说明请求绕过了指定的 SOCKS5 端口。如果尝试 23456，说明这个测试没有复现问题，建议先排查其他原因。

## 获取安装包

打开本仓库顶部的 [Actions → Build R1](https://github.com/marvinsir/fancyss-arm-lite-ac1900p/actions/workflows/build.yml)，点开成功的运行记录，从 Artifacts 下载 R1。解开外层 ZIP，保留里面的 tar.gz。下载工作流产物需要登录 GitHub，过期后可以自行构建。

也可在 Debian 13 或具备 Bash、GNU tar、gzip、xz、patch、curl、coreutils 的 Linux 上运行：

```sh
bash build.sh
```

脚本从固定的 [FancySS 提交](https://github.com/hq450/fancyss/tree/20ce2607c11bd9dc9b365ca4dd3a75ec62e664b2) 下载 ARM Lite 包，并校验 [static-curl 8.24.0 linux-armv5-musl](https://github.com/stunnel/static-curl/releases/tag/8.24.0) 的压缩包与可执行文件。处理预编译文件，未重新编译 Xray。构建过程核对内部清单和最终 SHA256，校验失败即停止。

文件名为 `fancyss_arm_lite_3.7.1_AC1900P_R1.tar.gz`。SHA256 如下。

```text
986eb80051561a1341c737d77de8c53f8abf4985792f0b7e872c44ee66e11acc
```

## 安装和回退

1. 导出配置并保存在本地，备好[原版 3.7.1 离线包](https://raw.githubusercontent.com/hq450/fancyss/20ce2607c11bd9dc9b365ca4dd3a75ec62e664b2/packages/fancyss_arm_lite.tar.gz)。确认 JFFS 有足够空间。
2. 关闭插件，在软件中心离线安装 R1 的 tar.gz。出现自检失败请停止，勿关闭核验。版本号仍是 3.7.1。
3. 刷新页面并启动，查看日志中带有 [AC1900P R1] 的记录。curl=0 且 HTTP 为 2xx 或 3xx 表示本次核验通过。检查实际访问和分流效果。
4. 需要回退时关闭插件，离线覆盖安装原版，必要时恢复备份。原版可能再次触发此前的问题。在线更新也可能覆盖补丁。

## 修改与验证

2026-12-30 的 R1 修正了安装脚本两处对 proxy 字符串的判断，更新空间清单，增加安装前自检、curl 退出码及 HTTP 状态码日志。保留系统 curl、TLS 证书验证和原有 HTTP 成功条件。未修改节点及分流配置逻辑。

已在 QEMU Cortex-A9（禁用 VFP 和 NEON）及 ARM926 用户态模拟环境验证本地 SOCKS5 域名转发和 TLS 204。模拟测试无法覆盖真实路由器的全部内核行为。

本仓库的补丁与构建脚本按 GPL-3.0 发布。上游软件及第三方组件保留各自许可。[反馈问题](https://github.com/marvinsir/fancyss-arm-lite-ac1900p/issues)时请注明机型、固件、插件版本及脱敏错误码，切勿公开登录密码、订阅地址、UUID 或完整配置。

[FancySS](https://github.com/hq450/fancyss) · [#33587](https://github.com/hq450/fancyss/issues/33587) · [#34019](https://github.com/hq450/fancyss/issues/34019) · [R1 patch](r1.patch) · [GPL-3.0](LICENSE)
