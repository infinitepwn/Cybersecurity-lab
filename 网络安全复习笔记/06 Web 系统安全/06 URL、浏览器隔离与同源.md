---
tags: [网络安全, 章06]
---

# URL、浏览器隔离与同源

← [[06 Web 系统安全]]

## URL 拆开看

> [!quote] 课件原话 · 第 3 页
> URL：万维网上的资源地址

**理解**　`https://site.example:443/course?q=net#part1` 中，`https` 是协议，`site.example` 是主机，443 是端口，`/course` 是路径，`q=net` 是查询，`#part1` 是页面片段。浏览器只在本地使用片段，发给站点的 HTTP 请求会带上路径和查询。

## 同源判定

> [!quote] 课件原话 · 第 15 页
> 两个URL只有在协议、主机名和端口全部一致时才属于同一来源；路径不参与同源判定

**理解**　判断时比较有效端口。HTTPS 省略端口时按 443 处理。假设基准是 `https://site.example/a`。

| 比较 URL | 判定 |
| --- | --- |
| `https://site.example:443/b` | 同源，有效端口都是 443 |
| `https://site.example:8443/a` | 端口不同 |
| `https://api.site.example/a` | 主机名不同 |
| `http://site.example/a` | 协议不同 |

## 浏览器隔离

> [!quote] 课件原话 · 第 11 页
> 浏览器用沙箱隔离网页与宿主系统，用同源策略隔离不同网络来源的数据。

**理解**　沙箱限制渲染进程访问本机文件等系统资源，同源策略限制网页读取其他来源的数据。服务端可用 CORS 明确授权某些跨源读取。站点隔离进一步把不同站点内容分配到不同进程。Cookie 的 SameSite 使用站点关系，参见 [[06 Cookie、Session 与登录状态]]。

*课件 chap06Web 系统安全.pdf 第 3–19 页*
