# Chamomile Emacs

面向原生 GNU/Linux 的个人 Emacs 配置，当前使用 Emacs 31.1。
功能配置直接维护在对应的 `lisp/init-*.el` 中，不使用后置覆盖文件。

## 配置结构

| 文件 | 作用 |
|---|---|
| `early-init.el` | 启动优化与初始界面设置 |
| `init.el` | 模块加载入口 |
| `lisp/init-const.el` | 共享路径和版本判断 |
| `lisp/init-custom.el` | `chamomile-*` 选项定义 |
| `lisp/init-funcs.el` | 公共辅助函数 |
| `lisp/init-package.el` | 软件源和包管理 |
| `lisp/init-ui.el` | 主题、透明度、行号等界面设置 |
| `lisp/init-dashboard.el` | Dashboard 和保存的会话列表 |
| `lisp/init-compile.el` | 项目编译命令识别与重新编译 |
| `lisp/init-go.el` | Go Tree-sitter 模式及工具安装器 |
| `lisp/init-python.el` | Python、ty 和 Ruff |
| `custom.el` | 个人信息、字体及选项值；由模板首次生成 |
| `site-lisp/` | 手动维护的扩展 |

已删除的可选模块不再从入口加载。第三方插件安装在 `elpa/`，不要直接修改其中的文件。

## 运行时数据

运行时数据按来源保存在 `.cache/`，包括书签（`bookmark/`）、项目列表（`project/`）、手动保存的会话布局（`project-x/`）及 Org ID 索引（`org/`）。这些目录中有需要保留的个人数据，不应当作可随意删除的临时文件。

`package-quickstart.el` 必须留在根目录，其相对路径依赖这里的 `elpa/`。

## 个人设置

修改功能时直接编辑对应模块。字体目前在 `custom.el` 的
`chamomile-setup-fonts` 中设置，字号整数单位为十分之一 point。

常用选项示例：

```elisp
(setq chamomile-theme 'doom-solarized-dark-high-contrast)
(setq chamomile-package-archives 'bfsu)
(setq chamomile-icon t)
(setq chamomile-lsp t)
(setq chamomile-tree-sitter t)
```

也可以通过 `M-x customize-group` 选择 `chamomile` 查看选项。
源文件保留简短的 `Commentary` 和 `Code` 节。

## 快捷键

### 联想规则

键位按「类别 + 动作」组织，前缀字母取自英文首字母，方便记忆：

| 前缀 | 含义 | 助记 |
|---|---|---|
| `M-s` | 搜索 | **S**earch |
| `M-g` | 跳转 | **G**oto |
| `C-c <字母>` | 类别 | 见下表 |
| `F 键` | 场景切换 | 功能键 |

`C-c` 类别前缀：

| 前缀 | 类别 | 助记 |
|---|---|---|
| `C-c o` | Org | **O**rg |
| `C-c d` | 字典 | **D**ict |
| `C-c l` | 链接 | **L**ink |
| `C-c c` | 颜色/Consult | **C**onsult |
| `C-c m` | 多光标 | **M**ultiple cursors |
| `C-c w` | 窗口 | **W**indow |
| `C-c t` | 待办 | **T**odo |

### 场景（功能键）

| 键 | 作用 |
|---|---|
| `F2` | 打开/刷新 Dashboard |
| `F5` | 启动调试（dape） |
| `M-F5` | 调试菜单（单步/断点） |
| `F7` | 写作模式（olivetti） |
| `F8` | 文件树（treemacs） |
| `s-F7` | 演示（dslide） |
| `s-F12` | 番茄钟 |

### 文件与 Buffer

| 键 | 作用 |
|---|---|
| `C-x b` | 切换 Buffer（consult） |
| `C-x 4 b` | 其他窗口切换 Buffer |
| `C-x C-b` | Buffer 列表（ibuffer） |
| `C-x C-r` | 最近文件（recentf） |
| `C-x C-d` | 目录跳转 |
| `C-c k` | 剪贴板历史 |
| `M-y` | 粘贴历史 |
| `M-#` / `M-'` | 读取/保存寄存器 |

### 搜索（`M-s` = Search）

| 键 | 作用 |
|---|---|
| `C-s` | 当前 Buffer 内搜索 |
| `M-s r` | ripgrep 项目搜索 |
| `M-s g` | grep |
| `M-s G` | git grep |
| `M-s l` | 当前 Buffer 行搜索 |
| `M-s L` | 多 Buffer 搜索 |
| `M-s d` | 按文件名找文件 |
| `M-s s` | 高亮当前符号 |
| `C-c r` | ripgrep（快捷键） |

### 跳转（`M-g` = Goto）

| 键 | 作用 |
|---|---|
| `M-g g` | 跳到指定行 |
| `M-g e` | 跳到编译错误 |
| `M-g f` | 跳到诊断（flymake） |
| `M-g i` | 当前文件大纲（imenu） |
| `M-g m` | 跳到标记 |
| `C-.` | 大纲（快捷键） |
| `M-.` | 万能动作（embark） |

### 编辑

| 键 | 作用 |
|---|---|
| `C-c m` | 多光标菜单 |
| `M-/` | 代码补全 |
| `C-x u` | 撤销历史树（vundo） |
| `M-i` | 高亮当前符号 |
| `M-o` | 打开光标处链接 |

### Org 笔记（`C-c o`）

| 键 | 作用 |
|---|---|
| `C-c o a` | 日程（agenda） |
| `C-c o b` | 切换 Org Buffer |
| `C-c o x` | 快速捕获（capture） |
| `C-c C-t` | 切换 TODO 状态 |
| `C-c C-x C-a` | 归档子树 |
| `C-c C-x C-w` | 剪切子树 |

### 字典与翻译（`C-c d`）

| 键 | 作用 |
|---|---|
| `C-c d f` | 查词（fanyi） |
| `C-c d d` | 双向查词 |
| `C-c d h` | 查词历史 |
| `C-c g` | Google 翻译 |

### 链接（`C-c l`）

| 键 | 作用 |
|---|---|
| `C-c l o` | 打开链接 |
| `C-c l c` | 复制链接 |

### 窗口与终端

| 键 | 作用 |
|---|---|
| `C-c w` | 窗口管理菜单 |
| `C-x m` | 终端（ghostel） |
| `C-x j` | RSS（elfeed） |

### 版本控制

| 键 | 作用 |
|---|---|
| `C-x v =` | 查看 diff（diff-hl） |
| `C-x v d` | 仓库状态 |
| `C-x v l` | 提交日志 |

### 语言与调试

| 键 | 作用 |
|---|---|
| `C-c f` | 当前文件诊断 |
| `C-c t j` | Go 运行测试 |
| `C-c t x` | Go 运行程序 |
| `M-x compile` | 编译（按项目推断命令） |
| `M-x recompile` | 复用上次编译命令 |

`F6` / `C-F6` 设置菜单已移除；功能开关和模式栏选项直接在对应的 `lisp/init-*.el` 中配置，主题与软件源等个人选项在 `custom.el` 中配置。

配置仓库的更新由 Git 或 Magit 手动管理，不使用一键更新配置命令。

## 项目会话

会话由 `project-x` 管理，保存数据位于 `project-window-list`。
自动保存关闭，Dashboard 的 Restore 区域列出可恢复的项目布局。

- `C-x p w`：保存当前布局。
- `C-x p l s`：另存为命名布局。
- `C-x p l l`：切换布局。
- `C-x p l d`：删除布局。
- `C-x p r`：修改项目会话显示名称。
- `C-x p d`：删除项目会话记录，不删除源码。

保存会话不等于保存文件内容；先保存源码，再保存布局。

## 开发工具

- Go：使用 `go-ts-mode`、Eglot/gopls 和 gofmt。`C-c t j` 运行项目测试，
  `C-c t x` 执行 `go run .`。
- `M-x go-install-tools` 逐个检查并安装缺失工具，复用包括 pacman 安装的
  gopls 在内的已有程序，不在打开文件时自动批量安装。
- 当前 Go 工具目录为 `~/.local/share/go/bin`，追加到工具搜索路径。
- Python：ty 提供类型诊断，Ruff 通过 Flymake 检查代码；Eglot 接管后仍保留 Ruff 后端。
- Tree-sitter 语法库保存在 `tree-sitter/`；Ghostel 原生模块保存在 `.cache/`。

外部编译器、语言服务器和格式化工具需要在 Emacs 的 `exec-path` 中可见。

## 许可与来源

许可证正文见 [LICENSE](LICENSE)，上游来源与集中保存的版权声明见 [NOTICE](NOTICE)。
重命名配置不改变上游代码的作者归属。第三方插件保留各自的许可文件。
