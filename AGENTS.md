# Chamomile Emacs — 项目维护说明

## 项目定位

这是面向原生 GNU/Linux 的个人配置，不是跨平台发行版。
当前使用 Emacs 31.1，仓库为 https://github.com/Chamomile-zh/emacs-change。
用户明确要求删除的模块不要恢复；本文件「已删除模块」一节的清单具有最高优先级。

## 修改与验证

- 用 `emacsclient --eval` 进行求值、括号检查和测试；不要直接启动 `emacs` 或使用 `--batch`。
- 如果 server 不可用，请说明验证受阻；可以用 Python 脚本做括号平衡检查作为临时替代，但不要声称等价于 `check-parens`。
- 不要为了中断测试向 Emacs 发送终止信号，也不要擅自放弃未保存的用户 Buffer。
- 只为验证而创建的临时 Buffer 不要伪装成已修改的用户文件；如需设置文件名，清理前确保不会触发保存提示。
- 测试编译或工具安装时应 mock 外部执行入口，除非用户明确要求实际执行。
- 不随意重新加载完整启动流程；命名空间迁移优先在重启后验证，避免旧 Hook 与新函数混用。
- 用 edit 工具对同一文件做多处删除时，各 `oldText` 之间不能有重叠或嵌套；若两处改动都包含相同的行（例如同一个函数名出现在两个 use-package 块里），必须拆成两次独立的 edit 调用，否则会破坏文件。

```sh
emacsclient --eval '(with-temp-buffer (emacs-lisp-mode) (insert-file-contents "/path/to/file.el") (check-parens))'
```

## 配置组织

加载基础顺序：

```text
early-init.el
  → init.el
  → init-const
  → init-custom
  → init-funcs
  → init-package
  → init-base、界面与编辑模块
  → 项目、语言等功能模块
```

- 功能设置直接放在相应 `lisp/init-*.el` 中，不增加后置覆盖文件。
- `custom.el` 用于个人选项、字体和 Custom 保存值。**不再**由 `custom-example.el` 自动生成（首次启动复制逻辑已移除）；`custom-example.el` 只是手动参考模板，缺失时 `find-custom-file` 会报错而不是复制模板。
- 不修改 `elpa/` 中的第三方插件或生成的缓存来实现持久配置。
- 不引入循环依赖；基础函数不能反向要求高层功能模块。
- `init-compile.el` 管理智能 `compile` 和复用最后一次命令的 `recompile`。
- Dashboard 的 Restore 区域读取 `project-x` 会话数据，不自行保存布局。
- 项目会话采用手动保存，不重新开启 idle 自动保存。
- 修改快捷键绑定时，必须同步更新 `README.md` 的「快捷键」章节，保持文档与代码一致；快捷键设计遵循「前缀 = 类别首字母（联想）、子键 = 动作首字母」的原则。

## 已删除模块（勿恢复）

- `F6` 全局开关菜单和 `C-F6` 模式栏设置菜单已删除；这些设置通过配置文件维护，不恢复交互式设置菜单。其他操作型 Hydra 菜单保留。

以下内容用户已明确删除，出现缺失或引用报错时，应清理引用而不是恢复：

- 整个文件：`lisp/init-markdown.el`（不写 Markdown）、`lisp/init-treemacs.el`（不用文件树）。
- `lisp/init-edit.el` 删除的包：`avy`、`ace-pinyin`、`avy-zap`、`mwim`、`goto-chg`、`expand-region`、`smart-region`、`kirigami`、`drag-stuff`、`flyspell`、`iedit`（后两个依赖 `avy`，一并删除）。
- `lisp/init-prog.el` 删除的包：`quickrun`、`cue-sheet-mode`、`dart-mode`、`v-mode`、`vimrc-mode`、`julia-mode`/`julia-ts-mode`、`mermaid-mode`/`mermaid-ts-mode`、`scala-mode`/`scala-ts-mode`、`swift-mode`/`swift-ts-mode`、`fish-mode`。
- `lisp/init-org.el` 删除的包：`org-roam`、`org-roam-ui`（用户不用双链笔记，避免 SQLite/Node 依赖）。
- 连带清理过：`init-window.el` 的 popper 列表、`init-markdown` 相关的 `markdown-mode`/`gfm-mode` 引用、`consult-flyspell`、`init-hydra.el` 的拼写检查开关、`init-highlight.el` 的 iedit 联动 hook、`init-utils.el` 的 `C-c n` which-key 前缀。

## 命名与文件头

- 用户配置 API 使用 `chamomile-*`，例如 `chamomile-theme`、`chamomile-lsp`。
- 内部函数／变量优先使用 `chamomile--`，局部模块可以使用模块前缀。
- 不新增旧命名空间的永久兼容别名；迁移时同步修改所有引用和用户保存的选项。
- 保留 `lexical-binding: t`。
- 入口和用户可编辑文件保留 `no-byte-compile: t`；核心 `lisp/init-*.el` 不加该标记。
- 保留标准的 `;;; Commentary:` 和 `;;; Code:`，Commentary 用简短说明即可。
- 上游版权声明集中保存在 `NOTICE`，许可证正文为 `LICENSE`，不要删除或改写成个人原创归属。

## 必须保留的启动与资源管理

- `early-init.el` 的 GC 临时放宽必须由 `gcmh-mode` 恢复，不要禁用 gcmh。
- `file-name-handler-alist`、加载后缀等启动优化使用词法闭包恢复，不创建不存在的备份变量。
- 保留图形界面与终端的必要判断；不要重新引入 Windows、macOS 或 WSL 兼容层。
- 字体目前由 `custom.el` 的 `chamomile-setup-fonts` 维护，避免在多个模块重复覆盖。
- 包 quickstart 缓存可能过期；新增包后确认 `load-path` 和下一次启动都能找到它。
- **`package-quickstart.el` 不能移出主目录**：它的内容按自身所在目录计算 `elpa/` 的 load-path，移到 `.cache/` 会导致所有包路径指向 `.cache/elpa/`（不存在）。它是自动生成的，且已在 `.gitignore` 中，留在主目录即可。

## 缓存目录

运行时数据统一重定向到 `.cache/` 下，按来源分目录。根常量是 `init-const.el` 里的 `chamomile-cache-dir`：

| 来源 | 位置 |
|---|---|
| auto-save | `.cache/auto-save-list/` |
| tramp | `.cache/tramp` |
| save-place | `.cache/save-place/places.eld` |
| recentf | `.cache/recentf/recentf.eld` |
| savehist | `.cache/savehist/history` |
| bookmark | `.cache/bookmark/bookmarks.eld` |
| project.el | `.cache/project/projects.eld` |
| project-x | `.cache/project-x/project-window-list` |
| org-id | `.cache/org/id-locations.eld` |
| 手动截图归档 | `.cache/screenshots/`（不是插件自动缓存） |
| elfeed | `.cache/elfeed/` |
| persistent-scratch | `.cache/persistent-scratch/`（scratch + backups） |
| multiple-cursors | `.cache/multiple-cursors/mc-lists.el` |
| native-comp（eln-cache） | `.cache/eln-cache`（经 `startup-redirect-eln-cache`） |

`.cache/` 在 `.gitignore` 中。不要把 `elpa/`、`site-lisp/`、`snippets/`、`package-quickstart.el` 移进 `.cache/`。

## 语言工具与 LSP

- LSP 统一使用 **Eglot**（`init-lsp.el`），不使用 `lsp-mode`。
- Go：内置 `go-ts-mode` + gopls，不恢复传统 `go-mode` 依赖。
- TypeScript/TSX：内置 `typescript-ts-mode`/`tsx-ts-mode` + `typescript-language-server`（tsls）。`init-web.el` 的回退判断需同时满足 tree-sitter 可用、mode 存在、且 `(treesit-ready-p 'typescript)` 才走内置模式。
- Zig：第三方 `zig-mode` + `zls`（`init-zig.el`）；Emacs 31 无内置 `zig-ts-mode`。
- Python：Eglot + ty 与 Flymake/Ruff；Eglot 会替换诊断后端，必须在接管后重新注册 Ruff。
- Tree-sitter 语法库是手动编译的 `.so`，保存在 `tree-sitter/`（含 typescript、tsx、bash、cpp、go 等）；该目录被 `.gitignore` 忽略，换机需重新编译。
- 语法库、语言服务器、编译器和 Emacs 插件是不同依赖，排查时分别验证。
- 安装器只安装缺失的外部工具，已有系统程序继续复用，尤其是 pacman 管理的 gopls。
- 当前 GOBIN 为 `~/.local/share/go/bin`，追加到路径以保留系统工具优先级。

## 版本控制

- 配置仓库更新由 Git 或 Magit 手动管理，不用一键更新命令。
- 改动验证通过后应及时 `git commit` 并 push，不要把多轮改动长期堆在工作区，避免 `git checkout` 或 reset 误丢修改。
- `custom.el`、`.cache/`、`tree-sitter/`、`eln-cache/`、`package-quickstart.el` 等在 `.gitignore` 中，不进仓库。
