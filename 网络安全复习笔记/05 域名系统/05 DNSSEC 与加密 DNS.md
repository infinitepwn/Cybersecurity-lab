---
tags: [网络安全, 章05]
---

# DNSSEC 与加密 DNS

← [[05 域名系统]]

## 数据签名如何验证

> [!quote] 课件原话 · 第 68 页
> 目标:确保 DNS 记录的真实性和完整性

**理解**　验证从本地配置的根信任锚开始。父区用受信任的签名保护 DS，DS 对应子区的 DNSKEY，解析器再使用可信的子区密钥校验记录集的签名。

> [!quote] 课件原话 · 第 69 页
> 授权签名者(DS)：存储子区域 DNSKEY 记录的哈希值（散列值），该记录由父区保存和发布，用于在父子区之间建立信任链，验证子区 DNSKEY 的真实性

**理解**　父区签署包含摘要的 DS 记录集。验证者核对摘要，确认要信任哪把子区公钥。课件采用双密钥模型。KSK 签署 `DNSKEY` 记录集，ZSK 签署区内的数据记录集，签名数据置于 `RRSIG`。通过 `NSEC` 等机制可以验证某个名称或记录类型的不存在。

### 图解 · DNSSEC 信任链

```mermaid
flowchart LR
    A["验证者配置<br/>根信任锚"] --> B["验证父区签名<br/>获得可信 DS"]
    B --> C["DS 与子区 DNSKEY<br/>摘要匹配"]
    C --> D["验证子区 DNSKEY 记录集<br/>并建立可信密钥"]
    D --> E["用可信密钥验证<br/>记录集的 RRSIG"]
    E --> F["判断已签名数据<br/>来源与完整性"]
    classDef blue fill:#e8f1fb,stroke:#4385c5,color:#193a59
    classDef green fill:#e5f6f0,stroke:#2a9d75,color:#174a3b
    classDef orange fill:#fff1e2,stroke:#db8a36,color:#5b3715
    class A,B,C,D blue
    class E,F green
```

**理解**　链上的每一步都需要验证，不能只看见 DNSKEY 就直接信任它。DNSSEC 验证已签名数据的来源与完整性；查询链路是否加密另由 DoH、DoT 等机制解决。

### 第 73 页的红色数字怎么串起来

> [!danger] 图中红字 · 从信任锚到 A 记录
> 红色数字是密钥标记（Key Tag），帮验证器找候选密钥。沿着图从左上读到右侧，再回到左下。**父区签 DS，子区用自己的密钥签记录集**。

![[red-05-keytags.png|620]]

1. 从本地信任的根密钥 **8907** 出发，验证根的 DNSKEY 记录集。根区用图中的 2983 签署子区的 DS 记录集。
2. 验证 DS 签名后，把子区名称与候选 DNSKEY 的记录数据按规范拼接，重新计算摘要，与 DS 中的摘要比较。这样可确认 `org.` 的 **7834**，并用它验证该区的 DNSKEY 记录集。
3. 用 `org.` 的 5612 验证 `example.org.` 的 DS 记录集，同理确认 **4252**。验证子区的 DNSKEY 记录集后，才信任其中的 **1111**，用它核验 `www.example.org.` 的 A 记录集签名。

> [!warning] 读图勘误
> 按图中箭头和目标名，根区框的 `net. DS` 应读作 `org. DS`，左下框的 `foo.net. DNSKEY` 应读作 `example.org. DNSKEY`。图中数字只是示例。密钥标记有可能重复，仍要核对摘要并验证签名。参见 [RFC 4034 第 5 节](https://www.rfc-editor.org/rfc/rfc4034#section-5)。

> [!quote] 课件原话 · 第 66 页
> DoH（DNS over HTTPS）：它通过在HTTPS会话中封装DNS请求和响应来加密DNS流量。

**理解**　DoH 保护客户端与递归解析器之间的传输。若要验证答案中的记录来源和完整性，需要验证 DNSSEC 签名及其信任链。

| 技术 | 保护对象 | 典型边界 |
| --- | --- | --- |
| DNSSEC | 已签名的资源记录集及其来源与完整性 | 验证者必须建立信任链并执行验证 |
| DoT、DoH、DoQ | 客户端与所选解析器之间的 DNS 通信 | 分别使用 TLS、HTTPS、QUIC 建立受保护的传输 |
| HTTPS 的 Web PKI | 浏览器连接的主机名与服务器身份 | 核对证书链、主机名及对端对私钥的控制 |

> [!example] 两个问题一起看
> DoH 连接能保护传输到解析器的查询与应答。解析器若交付错误地址，验证签名与信任链的工作可由 DNSSEC 承担。之后访问该地址时，HTTPS 还要检查网站证书。

参见 [[05 DNS 风险与防护]] 和 [[06 Web 系统安全]]。

*课件 Chap05域名系统.pdf 第 65–74 页*
