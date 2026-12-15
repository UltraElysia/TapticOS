# TapticOS Unified v1.0

小米 17 Ultra（25128PNA1C）触觉增强模块。通过 KernelSU 在启动 post-fs-data 阶段对 `/odm/firmware/` 下 RTP 文件做单文件 bind mount；不改 HAL、驱动、Vmax、制动与硬件保护机制。Effect7 键盘改用的 `86_lockscreenCameraEntry` 是原厂自带波形。

## v1.0 内容（每个 Effect 独立校验、独立 bind，失败只回退该项）

| 目标文件 (Effect) | 采用波形 | 字节 | 说明 |
|---|---|---|---|
| `0_click_P_RTP.bin` (Effect0) | P245 90% | 312 | 普通点按，保留既有手感 |
| `2_tick_P_RTP.bin` (Effect2) | 原厂 `217_CameraShutter` | 272 | 轻触/轻量颗粒，较轻 |
| `4_pop_P_RTP.bin` (Effect4) | 原厂 `410_longpress` | 511 | 长按/低频厚感 |
| `5_heavyClick_P_RTP.bin` (Effect5) | H3 90% | 324 | 重触，清脆紧致 |
| `7_ringTone2_P_RTP.bin` (Effect7) | 原厂 `86_lockscreenCameraEntry` | 232 | 键盘，力度更强（短促） |

Effect3（原厂 THUD）及其它 Effect 保持原厂不动。系统 `sys.haptic.*` 语义映射未改，继续沿用原厂调用链。

### SHA-256

- `0_click_P_RTP.bin`：`1735b998b3d4aae63176b5a1b9127c0d02c806716b0e2eab91b101a3bb5703c8`
- `2_tick_P_RTP.bin`：`094646671553b37f362b7ede2d120577a5b517f4b6cbbad06fa5f5c8408b9b04`
- `4_pop_P_RTP.bin`：`eab52ca91ee37b68127a991ee5558de165835d3f99ddf96a20552fca318e62dd`
- `5_heavyClick_P_RTP.bin`：`df9e988365d0961569f010bb2423701deed57766871d073e8776ef808ca41de7`
- `7_ringTone2_P_RTP.bin`：`1b665bc5344a7f9a60b5c461e0a7f5bc227ae638af30a4a253760290ddd9c36e`
- 安装包 `taptic_os_v1.0.zip`：`c7de55008224ce7e6fc551f47f6ddfcacb95ad57df70608ffb111104c6d000c9`

## 安装

1. 下载 `taptic_os_v1.0.zip`，用 KernelSU Manager 安装（或 `ksud module install taptic_os_v1.0.zip`）。
2. 手动重启。日志：`/data/local/tmp/taptic_os.log`。

## 卸载与独立回滚

- 整体卸载/回滚：`ksud module disable taptic_os && reboot`（或 `ksud module uninstall taptic_os`）。
- 单独跳过某一项：在模块目录 `files` 同级 touch 对应标记文件后重启即可保留该项原厂：`skip_click0`、`skip_tick2`、`skip_pop4`、`skip_heavy5`、`skip_kbd7`。

## 已知限制

- 仅 25128PNA1C 验证。其它机型仅在对应原厂目标 RTP 的 SHA-256 校验通过时才会覆盖，否则自动放弃该文件。
- Effect7 采用的 86 波形带固有负直流偏置（DC≈-10.75）、尾部 4 个零、长度 232B；其 RMS 89.0 高于原厂 Effect7 的 68.9、低于原厂 Effect2 的 91.2，模型在假设 f0/Q 下位移响应可高于原厂 Effect7 约 1.38 倍。属于原厂自带资源，未修改；如键盘连续输入时出现异常，可创建 `skip_kbd7` 后重启恢复原厂 Effect7。
- 手势等未由既有映射清晰区分的场景不强行拆分，保持原厂调用。
