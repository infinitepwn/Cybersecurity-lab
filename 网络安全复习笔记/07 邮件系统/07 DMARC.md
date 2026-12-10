---
tags: [网络安全, 章07]
---

# DMARC

上一级　[[07 邮件系统]]

> [!quote] 课件原话 · 第 61 页
> DMARC 协议引入了多认证标识符对齐机制，将 From 命令中的身份信息与 SPF 或 DKIM 的认证相互关联起来，并告诉收件人 MTA在SPF或DKIM验证失败时遵循特定操作。

**理解**　课件这里的 From 指邮件头部 `From:` 字段。SPF 和 DKIM 各自验证自己的身份标识，DMARC 再判断是否有一条通过认证的路径与 `From:` 域对齐。DMARC 检查失败后，收件方参考域名发布的策略处理

## 通过条件

下面任一条成立，邮件就通过 DMARC 检查

1. **SPF 通过**，且 SPF 验证的域与头部 `From:` 域对齐
2. **DKIM 通过**，且某个验证成功的 DKIM 签名域与头部 `From:` 域对齐

严格对齐要求域名完全一致，宽松对齐通常允许同一组织域下的不同子域

| 头部 From 域 | SPF 结果 | DKIM 结果 | DMARC |
| --- | --- | --- | --- |
| `univ.example` | `univ.example` 通过 | 失败 | 通过，经 SPF 路径 |
| `univ.example` | 失败 | `univ.example` 通过 | 通过，经 DKIM 路径 |
| `univ.example` | `sender.example` 通过 | `sender.example` 通过 | 失败，两条路径均未对齐 |

### 图解 · DMARC 的两条通过路径

```mermaid
flowchart LR
    F["邮件头 From 域"] --> A{"认证并对齐？"}
    S["SPF：连接 IP 获得<br/>信封域授权"] --> A
    D["DKIM：签名验证通过<br/>得到签名域 d="] --> A
    A -->|"SPF 或 DKIM 至少一条<br/>通过且与 From 域对齐"| P["DMARC 通过"]
    A -->|"两条路径都未满足"| Q["DMARC 失败<br/>参考域名发布的处置策略"]
    classDef blue fill:#e8f1fb,stroke:#4385c5,color:#193a59
    classDef green fill:#e5f6f0,stroke:#2a9d75,color:#174a3b
    classDef orange fill:#fff1e2,stroke:#db8a36,color:#5b3715
    class F,S,D,A blue
    class P green
    class Q orange
```

**理解**　SPF 检查的是与收件服务器直接连接的 IP 对信封域是否获授权，DKIM 检查的是签名；DMARC 还要把通过认证的域与用户看到的 `From:` 域比较。认证通过和身份对齐须出现在同一条路径上。

## 两条分支不能拼起来凑通过

设可见发件域为 `school.example`，题设确认 `notice.school.example` 和它属于同一组织域。SPF 对 `notice.school.example` 验证通过，DKIM 对 `d=school.example` 验证失败。只改变 SPF 对齐模式，结果会怎样？

> [!success]- 把认证结果和对齐条件分别代入
> **宽松对齐**时，SPF 通过且组织域相同，DMARC 通过。**严格对齐**时，SPF 通过但域名不同。DKIM 的域名虽然相同，验签却失败。因此 DMARC 失败。
>
> 用布尔式记就是 $(S \land A_S) \lor (D \land A_D)$。严格模式下代入 $(1 \land 0) \lor (0 \land 1)=0$。每一对括号都要在同一个认证机制内判断。
>
> 依据见 [RFC 9989 §4.4](https://www.rfc-editor.org/rfc/rfc9989#section-4.4)。有多条 DKIM 签名时，逐条检查是否存在一条同时满足两项条件的签名。

## 两个 From 和两个作者怎么分

> [!danger] 正文红字 · 第 69–72 页
> 先数 **From 字段有几份**，再数**字段内有几个邮箱**。两份 From 字段违反邮件格式要求。一份 From 字段可以列多个作者邮箱，此时还需要一个 Sender 字段，标明实际负责发送的单个邮箱。参见 [RFC 5322 第 3.6.2 节](https://www.rfc-editor.org/rfc/rfc5322#section-3.6.2)。

验证端和显示端若取了不同的身份，收件人看到的发件人可能与认证结果对应不上。题目问 DMARC 时，区分邮件头的 `From`、信封的 `MAIL FROM` 和签名的 `d=`，不要拿 `Sender` 直接替代对齐目标。

> [!warning] 能解析邮件格式，还要能确定作者域
> 一个 `From` 字段列多个作者时，不能直接从多个不同域里挑一个通过认证的域。按照 [RFC 9989 第 11.5 节](https://www.rfc-editor.org/rfc/rfc9989#section-11.5)，无法确定唯一作者域时，常规 DMARC 验证不能完成。另见 [[07-邮件攻击与防御#二、身份验证结果注入攻击|认证组件与对齐组件为何会得出不同的域]]。

## 策略与报告

域名所有者可以通过 DNS 发布策略，如 `none` 仅监测、`quarantine` 建议隔离、`reject` 建议拒收，还可声明报告接收地址。**认证结果、失败处置、客户端最终显示方式是三项独立判断**

相关　[[07 邮件投递与 SMTP]] · [[07 SPF]] · [[07 DKIM]]

*课件定位　PDF 第 61–76 页。三种场景的区别见 [[07-邮件攻击与防御#三种投递场景|共享、直接与转发 MTA]]。*
