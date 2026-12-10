---
tags: [网络安全, 章04, 读图]
aliases: [TCP 四次挥手, TIME_WAIT, CLOSE_WAIT]
---

# TCP 连接关闭与半关闭

[[04 传输层安全|第 4 章]] · [[04 TCP 三次握手与状态|先看建连]] · [[04 序列号、确认号与窗口|复习序号]]

**A 说「我发完了」，B 还能继续发吗？** 能。TCP 有两个传输方向，一个 FIN 只结束发送它的那一边。B 可以先确认 A 的 FIN，把最后的数据发完，再关闭自己的发送方向。两个 FIN 各要得到一次确认，这就有了常说的「四次挥手」。

## 先算四个报文

双方都在 `ESTABLISHED`。A 下一次发送从 `seq=101` 开始，B 从 `seq=501` 开始，先假设双方都没有剩余数据。下图每一行的状态按报文到达并处理后标注。

```mermaid
sequenceDiagram
    participant A as A（主动关闭）
    participant B as B（被动关闭）
    A->>B: FIN + ACK，seq=101，ack=501
    Note over A,B: A 在 FIN_WAIT_1，B 在 CLOSE_WAIT
    B->>A: ACK，seq=501，ack=102
    Note over A,B: A 在 FIN_WAIT_2，B 在等本地应用关闭
    B->>A: FIN + ACK，seq=501，ack=102
    Note over B: B 在 LAST_ACK
    A->>B: ACK，seq=102，ack=502
    Note over A,B: A 在 TIME_WAIT，B 收到确认后进入 CLOSED
```

第二行的 `ack=102` 确认了 A 的 FIN。第二行只发 ACK，B 自己的序号没有消耗，所以第三行仍能使用 `seq=501`。第四行的 `ack=502` 再确认 B 的 FIN。

> [!question]- 变式 · B 先单独确认 A 的 FIN，接着发送 30 字节，最后才单独发 FIN。A 的最后一个 ACK 怎么填？
> B 发的数据占用 501 到 530，FIN 占用 531，所以 A 最后发 `seq=102, ack=532`。A 的发送方向已关闭，仍可以接收和确认 B 的数据。这一段就是**半关闭**。
>
> 若 B 没有待发送的数据，并且本地应用很快也要关闭，第二、三步可以合在一条 `FIN+ACK` 里。这时共看到三条报文，两个方向依然都完成了关闭。

## 对照课件状态图

![[04-tcp-fsm.png|710]]

*《传输层安全》第 8 页。沿绿色的已建立状态往下读，左边看主动关闭，右边看被动关闭。哪一端先关闭与谁先发起连接无关。*

> [!warning] 右下角的箭头要改着读
> 课件把 `CLOSE_WAIT → LAST_ACK` 标成 `RECV:FIN`。对方的 FIN 在进入 `CLOSE_WAIT` 时已经收到了。接下来是**本地应用请求关闭，TCP 发出自己的 FIN**，进入 `LAST_ACK`。标准状态名用 `ESTABLISHED`，图里简写成了 `ESTABLISH`。见 [RFC 9293 §3.10.4](https://www.rfc-editor.org/rfc/rfc9293#section-3.10.4)。

| 如果停在这里 | 本端还在等谁 |
| --- | --- |
| `FIN_WAIT_1` | 已发 FIN，等对端确认自己的 FIN |
| `FIN_WAIT_2` | 本端 FIN 已确认，等对端结束发送 |
| `CLOSING` | 双方近乎同时关闭，已收到对方的 FIN，本端的 FIN 仍在等确认 |
| `CLOSE_WAIT` | 已收到对端 FIN，等**本地应用**结束发送 |
| `LAST_ACK` | 被动关闭方也已发 FIN，等自己的 FIN 被确认 |
| `TIME_WAIT` | 已回最后的 ACK，为对端可能重发的 FIN 保留状态，并留出旧报文在网络中消失的时间 |

**为什么最后还要等 2MSL？** MSL 是报文段最大生存时间。若最后的 ACK 丢失，B 会重发 FIN。A 还保留状态，就能再次回答 ACK 并重新计时。这段等待也让旧连接的迟到报文有时间失效，减少相同地址和端口组合被复用时的混淆。这里的 `2MSL` 不能直接换算成固定的两分钟。

> [!question]- 服务器上大量连接长时间在 CLOSE_WAIT，应该先看对端重传还是本地应用？
> 先查本地应用有没有读到流结束、是否仍有数据要写、异常路径有没有释放连接。若状态换成 `TIME_WAIT`，要结合主动关闭的频率和持续时间判断，正常短连接也会留下这类状态。
>
> **半连接与半关闭**　握手中的 `SYN_RECEIVED` 还在等建连所需的确认。这里的半关闭发生在已建连后，只有一个发送方向结束。

*《传输层安全》第 8 页。算例为补充，正常关闭与同时关闭见 [RFC 9293 §3.6](https://www.rfc-editor.org/rfc/rfc9293#section-3.6) 的图 12、13。*

[[04 本章自测]] · [[00-九章读图与推演|跨章练习]]
