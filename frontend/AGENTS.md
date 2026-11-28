# 前端排版契约

[typography.css](src/styles/typography.css) 定义全局字体、字号、字重和行高。工作台、表格、表单和弹层共用同一套字体回退顺序：PingFang SC → Hiragino Sans GB → Microsoft YaHei → Noto Sans CJK SC → system-ui → sans-serif。

| 文字角色 | 桌面字号 | 窄屏字号 | 字重 | 行高 | 用法 |
| --- | ---: | ---: | ---: | ---: | --- |
| 应用名称 | 16 px | 16 px | 700 | 1.5 | `--font-size-emphasis` |
| 主导航分组 | 12 px | 12 px | 600 | 1.35 | `--font-size-meta` |
| 主导航项 | 13 px | 13 px | 400 / 当前项 650 | 1.5 | `--font-size-body` |
| 档案目录标签及目录项 | 11 px | 12 px | 标签 600 / 目录项 400 / 当前项 650 | 1.35–1.5 | `--font-size-meta` |
| 页面标题、详情面板标题 | 19 px | 20 px | 700 | 1.3 | 页面用 `h1`，面板标题用 `h2.type-title` |
| 页面或面板副标题 | 11 px | 12 px | 400 | 1.5 | `p.type-subtitle` |
| 档案摘要主行 | 15 px | 16 px | 700 | 1.5 | `--font-size-emphasis` |
| 区块标题 | 14 px | 15 px | 700 | 1.35 | `h2`、`h3` |
| 区块子标题 | 13 px | 14 px | 600 | 1.35 | `h4` 至 `h6` |
| 正文、常用输入 | 12 px | 13 px | 400 / 强调 600 | 1.5 | 继承正文或使用 `--font-size-body` |
| 列表记录名称 | 12 px | 13 px | 650 | 1.35 | `.record-name` |
| 表头、列表字段及操作 | 11 px | 12 px | 表头及关键字段 600 / 操作 500 / 普通内容 400 | 1.35 | `--font-size-meta` |
| 标签页、表单标签、按钮、状态标签 | 11 px | 12 px | 500–650 | 1.35–1.5 | `--font-size-meta` |
| 列表时间、文件名、档案编号及个人辅助信息 | 10.5 px | 12 px | 400 | 1.35 | `--font-size-caption` |
| 普通标签、数量角标和次要注释 | 10.5 px | 12 px | 400–600 | 1–1.5 | `--font-size-caption` |
| 列表头像姓名首字 | 13 px | 14 px | 600 | 1.35 | `--font-size-subheading` |
| 头像预览中的姓名首字 | 48 px | 48 px | 700 | 1 | `--font-size-avatar` |

表中字号按浏览器根字号 16 px 换算。字号变量使用 `rem`。视口宽于 880 px 时，页面内容区、详情抽屉和内容区弹层使用桌面字号。宽度不超过 880 px 时使用窄屏字号。通过断点调整列宽、间距、换行和表单列数，支持浏览器缩放。

列表中的记录名称使用链接色，处理状态使用语义色。公司和学校用正文色和字重标明，来源、时间、文件名及个人辅助信息使用中性色。

新增页面时沿用语义标题层级。组件使用已定义的 `--font-size-*`、`--font-weight-*` 和 `--line-height-*` 变量。跨页面的排版调整在 `typography.css` 中统一修改，并更新本表。Vue 动态 `:style` 用属性名明确的对象字面量传递动态布局值，排版写在样式表中。

`pnpm run check:typography` 检查 CSS、Vue 样式块和模板中的内联样式。`pnpm run typecheck` 和 `pnpm build` 会先执行此检查，拦截组件中的硬编码字号、另定义的排版变量和动态排版样式。
