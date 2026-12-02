# 前端排版契约

[typography.css](src/styles/typography.css) 定义字体、字号、字重和行高。桌面优先使用本机字体，西文与数字使用 Helvetica Neue，中文依次回退到 Hiragino Sans GB、PingFang SC、Microsoft YaHei UI、Microsoft YaHei、Noto Sans CJK SC，最后使用系统无衬线字体。按钮、输入、表格和弹层沿用相同字体。

| 文字角色 | 桌面字号 | 字重 | 用法 |
| --- | ---: | ---: | --- |
| 工作台名称、导航项、导航分组 | 14 / 12 / 11 px | 700 / 500–650 / 600 | 侧栏 |
| 页面和详情标题 | 17.5 px | 700 | 页面使用 `h1`，详情使用 `h2.type-title` |
| 档案摘要姓名 | 13.5 px | 700 | `--font-size-emphasis` |
| 章节标题、章节小标题 | 13 / 12 px | 700 / 600 | `h2` 至 `h6` |
| 正文、输入、列表姓名 | 11.5 px | 400 / 姓名 650 | `--font-size-body` |
| 表头、列表字段、目录、按钮、标签页 | 10.75 px | 400–650 | `--font-size-meta` |
| 文件名、时间、档案编号、数量角标、辅助字段 | 10.5 px | 400–600 | `--font-size-caption` |
| 头像预览中的姓名首字 | 48 px | 700 | `--font-size-avatar` |

简历列表和简历详情按桌面核对场景使用独立层级。页面与抽屉标题 16 px，页签、表头、候选人姓名与章节标题 14 px，信息正文与行内操作 12 px，时间和字段标签 11 px，辅助提示、数量、文件副标题 10 px。状态与详情主标签最小高度 40 px，简历内容行最小高度 68 px，长内容自然撑高。

字号按浏览器根字号 16 px 换算，在 CSS 中使用 rem。桌面字号适用于视口宽于 880 px 的工作台内容区及相应弹层。正文行高 1.45，表格和紧凑标签行高 1.3，页面标题行高 1.26。间距与换行依据可用宽度调整，支持浏览器缩放。

[base.css](src/styles/base.css) 定义工作台颜色。姓名用海蓝色，任职机构用深青绿色，院校与技能用紫色，操作和选中项用青绿色，薪资及待核对项用琥珀色。状态同时提供文字，长段原文、日期、来源等保持中性色。

新增页面沿用语义标题层级。组件引用 `--font-size-*`、`--font-weight-*` 和 `--line-height-*` 变量。跨页面的排版调整写在 typography.css 中，并更新本表。Vue 动态 `:style` 使用属性名明确的对象字面量传递动态布局值。

`pnpm run check:typography` 检查 CSS、Vue 样式块和内联样式。`pnpm run typecheck` 和 `pnpm build` 会先执行此检查。
