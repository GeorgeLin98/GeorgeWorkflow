# MCP 与 FastMCP 速览

> 一句话：**MCP 是"协议"，FastMCP 是"写 MCP 服务最省事的 Python 框架"。**
> 想自己做一个能给 AI 调用的工具服务，用 FastMCP 几行代码就能起一个。

---

## 1. 先分清三个东西（别混）

| 名词 | 谁做的 | 到底是啥 |
|------|--------|----------|
| **MCP**（Model Context Protocol） | Anthropic 定的**协议标准** | 一套"AI 如何调用外部工具"的规矩。类比：MCP 之于 AI 工具，就像 HTTP 之于网页 |
| **MCP SDK** | 官方（协议发起方 / 官方 org 维护） | 按协议实现的**各语言代码包**（Python、TypeScript…），这个是"官方"的 |
| **FastMCP** | 起初是**第三方个人开源项目**，后并入官方 Python SDK | 一个**高层框架**，把写 MCP 服务的繁琐协议细节封装掉 |

> ⚠️ 常见误区：FastMCP 常被叫成"官方库"，严格说它**不是官方原创**——它是后来被官方**收编**进 Python SDK 的。
> 所以"官方"指的是 **SDK**；FastMCP 是被收编的框架层。

---

## 2. MCP 服务长什么样（协议要求它"自我介绍"）

一个 MCP 服务，客户端连上后会先"握手"，服务**必须回答**：

- **我是谁** —— `initialize` → 返回 `serverInfo`（名字 + 版本）
- **我有哪些工具** —— `tools/list` → 工具名 + 每个工具的参数 schema
- **怎么调** —— `tools/call`

好处：客户端**不用提前知道**你的接口长什么样，问一次就全知道了。
这是 MCP 区别于"普通 HTTP 接口"的核心——普通接口你不问它就不说，MCP 你一问它必须全说。

---

## 3. 用 FastMCP 写一个最小服务

### 3.0 两种来源（都叫 FastMCP）

```bash
# 独立库（第三方项目本体）
pip install fastmcp

# 官方 SDK（FastMCP 已内置在其中）
pip install mcp
```

```python
# 独立库写法
from fastmcp import FastMCP

# 官方 SDK 内置写法（等价）
# from mcp.server.fastmcp import FastMCP
```

### 3.1 代码（`server.py`）

```python
from fastmcp import FastMCP

mcp = FastMCP("demo", instructions="一个示例服务")

@mcp.tool()
def add(a: int, b: int) -> int:
    """两数相加"""
    return a + b

if __name__ == "__main__":
    # 远程服务：HTTP + SSE（底层 uvicorn）
    mcp.run(transport="sse", host="0.0.0.0", port=8010)

    # 本地进程：宿主直接拉起时用 stdio
    # mcp.run()
```

### 3.2 要点

- `@mcp.tool()` 装饰器：**函数名 = 工具名，类型注解 = 参数 schema，docstring = 工具说明**。
  这些会被自动翻译成 MCP 协议里的 `tools/list` 响应，**不用手写任何协议代码**。
- `transport="sse"` 起一个 HTTP+SSE 服务（内部是 uvicorn），供远程客户端连；
  `mcp.run()`（默认 stdio）适合被宿主当作本地进程直接拉起。

---

## 4. 一个真实例子（反推出来的）

公司内网的运维查询 MCP（日志 / MySQL / Redis / ClickHouse 数仓 / Doris / Mongo，`192.168.22.252:8010~8015`），
**不看源码、只从外面探**就能确认：

- HTTP 响应头 `server: uvicorn` → 跑在 **Python** 上
- SSE 首帧返回 `event: endpoint` + `/messages/?session_id=...`，且响应头带 `X-Accel-Buffering: no`
  → 是 **FastMCP 的 SSE 实现**特征
- `initialize` 自报 version `1.29.0`，**六个服务版本一致** → 同一套代码、同一次部署

**结论：这类自定义 MCP 服务，用 FastMCP 写是很常见的做法。**

---

## 5. 怎么验证一个 MCP 端点（没源码也能摸底）

```bash
# ① 看响应头（能看出用什么语言/服务器）
curl -isS http://HOST:PORT/sse

# ② 读 SSE 首帧，拿到回信地址
curl -N http://HOST:PORT/sse        # 输出里 event: endpoint 的 data 就是路径

# ③ 用它给的回信地址发 initialize（它会自报家门）
curl -X POST "http://HOST:PORT/messages/?session_id=xxx" \
  -H 'content-type: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"probe","version":"1"}}}'

# ④ 再发 tools/list，就能拿到它全部工具和参数
```

---

## 参考

- MCP 规范：https://modelcontextprotocol.io
- FastMCP（第三方项目）：https://github.com/jlowin/fastmcp
