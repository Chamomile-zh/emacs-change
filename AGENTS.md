# Chamomile Emacs — 项目维护说明

## 项目定位

这是面向原生 GNU/Linux 的个人配置，不是跨平台发行版。
当前使用 Emacs 31.1，仓库为 https://github.com/Chamomile-zh/emacs-change。
用户明确要求删除的模块不要恢复。

## 修改与验证

- 用 `emacsclient --eval` 进行求值、括号检查和测试；不要直接启动 `emacs` 或使用 `--batch`。
- 如果 server 不可用，请说明验证受阻，不要终止用户的 Emacs 进程。
- 不要为了中断测试向 Emacs 发送终止信号，也不要擅自放弃未保存的用户 Buffer。
- 只为验证而创建的临时 Buffer 不要伪装成已修改的用户文件；如需设置文件名，清理前确保不会触发保存提示。
- 测试编译或工具安装时应 mock 外部执行入口，除非用户明确要求实际执行。
- 不随意重新加载完整启动流程；命名空间迁移优先在重启后验证，避免旧 Hook 与新函数混用。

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
- `custom.el` 目前仍用于个人选项、字体和 Custom 保存值；首次由 `custom-example.el` 生成。
- 不修改 `elpa/` 中的第三方插件或生成的缓存来实现持久配置。
- 不引入循环依赖；基础函数不能反向要求高层功能模块。
- `init-compile.el` 管理智能 `compile` 和复用最后一次命令的 `recompile`。
- Dashboard 的 Restore 区域读取 `project-x` 会话数据，不自行保存布局。
- 项目会话采用手动保存，不重新开启 idle 自动保存。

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

## 语言工具

- Go 统一使用内置 Tree-sitter 模式，不恢复传统 `go-mode` 依赖。
- 安装器只安装缺失的外部工具，已有系统程序继续复用，尤其是 pacman 管理的 gopls。
- 当前 GOBIN 为 `~/.local/share/go/bin`，追加到路径以保留系统工具优先级。
- Python 使用 Eglot/ty 与 Flymake/Ruff；Eglot 会替换诊断后端，必须在接管后重新注册 Ruff。
- 语法库、语言服务器、编译器和 Emacs 插件是不同依赖，排查时分别验证。
