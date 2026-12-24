# origin-plotting

一个可独立安装、可直接转发的化学绘图 skill。它可以从表格数据生成出版级
PNG/PDF，自动拟合常见模型，并在需要时创建真正的 Origin 工程。

## 三种工作方式

- **默认、无需 Origin**：`scripts/plot_chem.py` 只用 Pillow 生成 300 dpi
  PNG、栅格 PDF 和拟合报告；适合单组 X/Y 数据。
- **进阶图形**：`scripts/plot_advanced.py` 通过 JSON 配置绘制多面板、
  双 Y 轴、插图、断轴、误差带、柱状图、饼图、箱线图、热图、等高线、
  3D 曲面和任意安全公式拟合，并可输出矢量 PDF。
- **真正的 Origin**：`scripts/origin_plot.ps1` 仅用于已授权、已激活的
  Windows Origin；没有许可时使用前两种方式，不交付带 demo 水印的图。

## 安装

需要 Python 3.9 或更高版本。压缩包只有一个顶层目录 `origin-plotting`，
因此可以直接解压到 Codex 或 Claude Code 的 skills 目录。

### Codex

先关闭 Codex，再在 PowerShell 中运行：

```powershell
Expand-Archive -LiteralPath '.\origin-plotting-skill.zip' `
  -DestinationPath "$env:USERPROFILE\.codex\skills" -Force
```

重新打开 Codex 后即可用 `$origin-plotting` 显式调用，或直接说
“用 Origin 绘图，数据在 data.csv”。

### Claude Code

把上面命令中的目标目录改为 `"$env:USERPROFILE\.claude\skills"`，其余相同。

### 安装到其他位置

也可以先解压到临时目录，再运行包内安装器。`codex`、`claude` 或 `all`
会把 skill 安装到对应用户目录；`-Destination` 可指定自定义目录。

```powershell
.\origin-plotting\scripts\install_agent_skill.ps1 -Agent all
.\origin-plotting\scripts\install_agent_skill.ps1 -Destination 'D:\skills\origin-plotting'
```

安装或更新后重启对应的 Agent。其他支持 `SKILL.md` 的 Agent 可以把
`origin-plotting` 目录放到自己的 skill 搜索路径中。

## 安装 Python 依赖

基础绘图只需要 Pillow 和 openpyxl：

```powershell
$skill = "$env:USERPROFILE\.codex\skills\origin-plotting"
python -m pip install -r "$skill\requirements.txt"
```

只有使用进阶模式时才需要 matplotlib、scipy 和 numpy：

```powershell
python -m pip install -r "$skill\requirements-advanced.txt"
```

Origin 路径不需要这些 Python 依赖，但需要 Windows、已安装且已激活的
Origin，以及与桌面用户一致的交互式终端会话。

## 快速验证

无需 Origin 的 Clausius-Clapeyron 示例：

```powershell
python "$skill\scripts\plot_chem.py" `
  --input "$skill\examples\clausius_clapeyron.csv" `
  --x invT_K --y ln_p_p0 --fit auto `
  --title "Saturated Vapor Pressure" `
  --xlabel "1/T (K^-1)" --ylabel "ln(p/p0)" `
  --outdir "$PWD\origin_output" --name vapor_pressure
```

预期的自动选择模型为 `linear`，拟合报告会写入
`vapor_pressure_fit.txt`，并生成同名 PNG 和 PDF。

进阶模式自带两个可直接运行的配置：

```powershell
python "$skill\scripts\plot_advanced.py" `
  --spec "$skill\examples\advanced\advanced_xy.json" `
  --outdir "$PWD\advanced_output" --name figure

python "$skill\scripts\plot_advanced.py" `
  --spec "$skill\examples\advanced\advanced_gallery.json" `
  --outdir "$PWD\advanced_output" --name gallery
```

如果机器装有 Origin，可先只做探测：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass `
  -File "$skill\scripts\origin_plot.ps1" -DetectOnly
```

## 包内内容

- `SKILL.md`：Agent 使用的主说明和模式选择规则。
- `agents/openai.yaml`：Codex 界面中的显示名称、简介和默认提示。
- `scripts/`：三个绘图后端与 Codex/Claude 安装器。
- `examples/`：轻量模式和进阶模式的实际输入示例。
- `requirements*.txt`：按需安装的依赖清单。
- `LICENSE`：MIT 许可证。

这是运行用 skill 包，不包含原开发仓库的跨 Agent 适配文件、CI 配置和
开发测试。此文件随 `v1.0.0` 发行包提供。
