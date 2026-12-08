# 位移台回卷计数下的采样触发和再定位

台架同时记录两路相位、绝对参考和申请。光学接口上的确认记录与坐标线独立。 采集记录为本地合成数据。回放时钟周期为 `clk` 10 ns。

`a/b` 正向序列为 00、01、11、10、00。`reference_valid` 携带绝对位置和代号，在与 `index_pulse` 都出现后构成参考。`start_pos/end_pos` 为申请的区间，`reverse` 指定进入方向。`opt_ack` 是光学头独立确认，`cancel` 与 `ticket` 用于主动取消，`take` 是主机许可。 `prefer_normal` 在发生冲突时给出台架本次需要先保普通窗口的意图。

## 记录格式

- `reverse-and-conflicting-windows`。跨过回卷后两个请求交叠，编码器反向再经过同一位置。
- `invalid-transition-and-reference`。跳变后参考和绝对值分开抵达，旧触发确认在此期间返回。

`captures/` 中每行是所有信号在一次输入变化时的快照。第一列为相对起点的十进制 ns 数，其他各列按下表顺序用十六进制表示。未列出的时刻保持上一组值。时钟由波形台架自己产生。

| 信号 | 位宽 |
| --- | ---: |
| `reset` | 1 |
| `a` | 1 |
| `b` | 1 |
| `index_pulse` | 1 |
| `reference_valid` | 1 |
| `reference_position` | 16 |
| `generation` | 4 |
| `request` | 1 |
| `urgent` | 1 |
| `reverse` | 1 |
| `start_pos` | 16 |
| `end_pos` | 16 |
| `ticket` | 8 |
| `opt_ack` | 1 |
| `cancel` | 1 |
| `take` | 1 |
| `prefer_normal` | 1 |

## 离线运行

工具版本为 Icarus Verilog 11.0、Yosys 0.23，使用 GNU Make。输入记录的 VCD 和探针的综合网表默认写入 `out/`。

```sh
make trace CASE=reverse-and-conflicting-windows
make synth
```

将 `CASE` 切换到另外一份采集记录即可独立回放。`trace` 显示原始线序和信号变化。`synth` 默认使用 `rtl/capture_tap.v` 的单拍输入探针。可指定 `TOP`、`RTL` 和 `OUT`，分别设置 Verilog 顶层、源码列表和输出目录。
