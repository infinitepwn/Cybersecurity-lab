---
tags: [网络安全, 章08]
aliases: [Netfilter hooks]
---

# Netfilter 报文路径

上一级　[[08 防火墙]]

> [!quote] 课件原话 · 第 19 页
> 是Linux操作系统的一个网络数据包过滤框架，提供了强大的数据包处理和防火墙功能

**理解**　这里的框架指 Netfilter。Linux 在报文进出和转发路径上设置钩子，报文经过相应位置时，内核可以执行过滤、连接跟踪或地址转换等处理

> [!quote] 课件原话 · 第 20 页
> 将钩子函数插入到协议栈的关键点，当数据包经过这些钩子点时，内核会调用相应的钩子函数进行处理。

**理解**　先问报文是**送给本机、经本机转发，还是由本机发出**。入站报文经过路由决策，会分到本机接收和转发两条路径

| 常见路径 | 顺序 |
| --- | --- |
| 外部 → 本机服务 | PREROUTING → 路由决策 → INPUT |
| 外部 → 经本机转发到其他主机 | PREROUTING → 路由决策 → FORWARD → POSTROUTING |
| 本机程序 → 外部 | OUTPUT → POSTROUTING |

可以把链看成沿途的处理位置。PREROUTING 在来包的路由决策前，POSTROUTING 发生在发出前。收到目标为本机管理服务的数据包应按 INPUT 分析，作为路由器代别的主机转送则按 FORWARD 分析

### 图解 · 本机接收、转发与本机发出

```mermaid
flowchart LR
    IN["外部来包"] --> PR["PREROUTING"] --> R{"路由决策"}
    R -->|"目标是本机"| I["INPUT"] --> LOCAL["本机服务"]
    R -->|"经本机转发"| F["FORWARD"] --> POST["POSTROUTING"] --> OUT["发出"]
    APP["本机程序"] --> O["OUTPUT"] --> POST
    classDef blue fill:#e8f1fb,stroke:#4385c5,color:#193a59
    classDef green fill:#e5f6f0,stroke:#2a9d75,color:#174a3b
    classDef orange fill:#fff1e2,stroke:#db8a36,color:#5b3715
    class IN,PR,R,I,O blue
    class LOCAL,APP green
    class F,POST,OUT orange
```

**理解**　先分清报文的目的地：发给这台 Linux 机器的走 `INPUT`，经过它去其他主机的走 `FORWARD`；本机程序发出的走 `OUTPUT`。这是钩子位置的简化图，具体处理还取决于表、规则和内核配置。

> [!example] 同一台 Linux 路由器上的两个方向
> 访问路由器自己运行的管理页面，对路由器来说是本机入站。访问经该路由器可达的另一台 Web 服务器，对路由器来说是转发。两条流量可以从同一个网口进入，仍走不同的链

有 DNAT 时，先按转换后的目的地址判断是送到本机还是继续转发。见 [[08 从实验拓扑判断跨区访问|Router1 管理页和 Router2 外部映射的区别]]。

相关　[[01 基础知识]] · [[08 iptables 表和链]]

*课件定位　PDF 第 19–26 页*
