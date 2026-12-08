# 不停录波时的触发取件与外存保留

采样源、取件端和触发窗口用同一台架记录。另附板载单端口存储的行为模型和测时入口。 采集记录为本地合成数据。回放时钟周期为 `clk` 10 ns。

`sample_valid` 选通每次样本及其 `seq`。`req` 带请求号、通道、触发号、前后点数和以控制拍表示的保护期限。`take_a/take_b` 是两个端的独立接收许可。`cancel` 按端和请求号取消既有取件。`after=0` 时区间到触发点结束。

## 记录格式

- `overlap-before-reuse`。写入越过环形位置时，一次短取件落在另一端请求的前段，随后取消长请求。
- `rollover-and-revoke`。两端在回卷附近分别申请，一端撤回时另一端仍保留覆盖样本。

`captures/` 中每行是所有信号在一次输入变化时的快照。第一列为相对起点的十进制 ns 数，其他各列按下表顺序用十六进制表示。未列出的时刻保持上一组值。时钟由波形台架自己产生。

| 信号 | 位宽 |
| --- | ---: |
| `reset` | 1 |
| `sample_valid` | 1 |
| `sample` | 12 |
| `seq` | 16 |
| `req` | 1 |
| `endpoint` | 1 |
| `ticket` | 8 |
| `trigger` | 16 |
| `before` | 7 |
| `after` | 7 |
| `deadline` | 10 |
| `take_a` | 1 |
| `take_b` | 1 |
| `cancel` | 1 |

## 离线运行

工具版本为 Icarus Verilog 11.0、Yosys 0.23，使用 GNU Make。输入记录的 VCD 和探针的综合网表默认写入 `out/`。

```sh
make trace CASE=overlap-before-reuse
make synth
```

将 `CASE` 切换到另外一份采集记录即可独立回放。`trace` 显示原始线序和信号变化。`synth` 默认使用 `rtl/capture_tap.v` 的单拍输入探针。可指定 `TOP`、`RTL` 和 `OUT`，分别设置 Verilog 顶层、源码列表和输出目录。
`make memory` 复核单端口 SRAM 的连续读返回和地址覆盖语义。两拍返回数据以发起请求拍的内容为准。

