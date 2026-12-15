# TapticOS Unified

小米 17 Ultra（25128PNA1C）触觉增强模块 —— **v0.1**

通过 KernelSU 在启动时用 bind mount 替换 `0_click_P_RTP.bin`（Effect 0 CLICK）与 `5_heavyClick_P_RTP.bin`（Effect 5 HEAVY_CLICK）两个原厂 RTP 波形文件；不改 HAL、驱动、Vmax、制动与保护机制。Effect 7（键盘）保持原厂不覆盖。

## v0.1 内容

| 文件 | 原始波形 | 处理 | 结果 |
|---|---|---|---|
| `0_click_P_RTP.bin` | P245 候选（246 Hz 风格） | 同波形等比放大到 8-bit 满幅 127 | peak 127 / RMS 59.01 / E 1,086,389 |
| `5_heavyClick_P_RTP.bin` | H3 候选（254 Hz 冲击+厚重） | 同波形等比放大到 8-bit 满幅 127 | peak 127 / RMS 54.42 / E 959,400 |

两个 payload 都保持原波形的相位、频率与包络结构，仅做振幅等比放大；保留原厂 `Vmax=8500mV` 增益映射与驱动保护逻辑。每个 payload 只命中 2 个 ±127 样本，无削波。

SHA-256：

- `files/0_click_P_RTP.bin`：`58e3b13e4678226607ce058eb526f160ed45da0e4072c5b86efebced4e37a4e3`
- `files/5_heavyClick_P_RTP.bin`：`554b8dfb291271401ddedab8f766e6a069edb1780eb65873d37d506c55957454`
- 模块包 `taptic_os_v0.1.zip`：`b4808e9e48c84a7b3320f45aa7bead428736038acd01af4858fec5bf2b653757`

## 安装

1. 下载 Release 里的 `taptic_os_v0.1.zip`。
2. 用 KernelSU Manager 安装，或：`ksud module install taptic_os_v0.1.zip`
3. 手动重启。启动后模块会在 post-fs-data 阶段校验源/目标 SHA-256 再 bind：
   - `mount --bind <模块>/files/0_click_P_RTP.bin /odm/firmware/0_click_P_RTP.bin`
   - `mount --bind <模块>/files/5_heavyClick_P_RTP.bin /odm/firmware/5_heavyClick_P_RTP.bin`

日志：`/data/local/tmp/taptic_os.log`。

## 卸载 / 回滚

```sh
ksud module disable taptic_os && reboot
```

重启后自动回到原厂 Effect0 / Effect5 波形。也可以先 `ksud module uninstall taptic_os`。

模块的 post-fs-data 只会覆盖校验通过的原厂目标（`0_click` 原厂 SHA `da5b69e2…3cae`、`5_heavyClick` 原厂 SHA `0f09917e…416f7`）；目标 SHA 意外变化时直接放弃覆盖、保留原文件，不做重试。

## 说明

- 仅针对 25128PNA1C（HyperOS / Android 17 / KernelSU）验证；其他机型/系统版本未验证，请勿直接使用。
- 替换后系统点击、按钮反馈与重触反馈的手感是 P245 / H3 风格（保留原波形质感），力度比原厂更接近满幅。若需要完全原厂手感，禁用模块重启即可。
- 本项目不修改 Vmax、HAL、驱动、制动和保护机制。
