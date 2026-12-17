# deploy/ 部署模板

| 文件 | 作用 |
|---|---|
| `Dockerfile` | 两阶段构建：拉取代理核心官方二进制 + 运行时镜像 |
| `config.template.json` | 节点配置模板（VLESS + WebSocket 单入站） |
| `entrypoint.sh` | 用环境变量渲染配置并启动核心 |

## 需要你替换/设置的占位符

| 占位符 | 含义 | 在哪设置 |
|---|---|---|
| `<CORE_RELEASE_TAG>` | 代理核心的官方发布版本号 | Dockerfile 的 `ARG CORE_VERSION` |
| `<CORE_RELEASE_HOST>` / `<CORE_RELEASE_PATH>` | 官方发布下载地址 | Dockerfile |
| `UUID` | 你的节点 UUID（自己生成，如 `uuidgen`） | 平台的环境变量设置里，**不要写进仓库** |
| `WSPATH` | WebSocket 路径，中性命名，如 `/api` | 平台环境变量，可选 |
| `PORT` | 监听端口 | 多数平台自动注入，不要写死 |

部署前再过一遍中性命名：服务名、镜像名、仓库名、变量名都不要带代理特征词（见 `../SKILL.md` 第二节）。
