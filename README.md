# 基于 IDL 的外业测量点坐标转换与图形化展示工具

> 测绘 / 遥感数据处理课程「案例综合试验」——方向一：测绘外业测量点坐标处理与可视化

本项目使用 **IDL 8.8（Windows）** 编写，采用经典 **Widget 图形界面**，完成外业测量点坐标文件的读取、X/Y 坐标字段识别与交换、二维散点图展示以及处理结果的另存。

- **仓库地址**：<https://github.com/gundum147/idl-survey-xy-tool>

---

## 一、功能概览

| 功能 | 说明 |
| --- | --- |
| 文件读取 | 支持 `.txt` / `.csv` 测量点文件；自动识别空白、制表符、逗号、分号分隔符；自动判断首行是否为表头；无表头时自动生成 `COL1`、`COL2`……字段名；自动跳过空行、`#` / `//` 注释行并去除 UTF-8 BOM |
| 坐标字段识别 | **自动识别**：优先按字段名识别（如 `X` / `Y`、`E` / `N`、`Easting` / `Northing`、`Lon` / `Lat`、`东坐标` / `北坐标` 等），识别不到时取前两个数值列；也可通过下拉框**手动指定** X、Y 字段（自动校验字段必须为数值列且 X、Y 不能相同） |
| 坐标交换 | 一键交换当前 X、Y 两个字段的**整列数据**，表格与散点图同步刷新；支持「Restore Original」恢复打开文件时的原始数据 |
| 二维散点图 | 在界面右侧绘制测量点散点图，自动计算坐标范围并留 5% 边距，坐标轴按范围自动选择小数位，避免科学计数法标签重叠；坐标轴标题随字段选择动态变化 |
| 结果另存 | 将当前（交换后的）数据按原表头另存为 TXT（制表符分隔）或 CSV（逗号分隔）文件，保留所有列 |
| 数据浏览 | 中部左侧表格显示全部字段与数据，自动估算列宽，可滚动、可拖动列宽；底部日志框记录每一步操作，并自动滚动到最新一行 |

> 说明：IDL 经典 Widget 的 Hershey 字体不支持中文，因此界面中的表头、日志和坐标轴文字会把非 ASCII 字符显示为 `?`；**内存中的原始数据与保存出的文件内容不受影响**。界面文字采用英文以保证在任何 IDL 环境下都能正常显示。

---

## 二、项目目录

```text
survey_xy_tool/
├── src/                      # IDL 源代码（.pro）
│   ├── survey_xy_tool.pro            # 程序入口：创建 Widget 界面与事件循环
│   ├── survey_xy_tool_event.pro      # 事件分发
│   ├── survey_xy_tool_open.pro       # Open File: 选择并读取文件
│   ├── survey_xy_tool_autodetect.pro # Auto Detect XY
│   ├── survey_xy_tool_pickcol.pro    # 下拉框选择 X / Y 字段
│   ├── survey_xy_tool_swap.pro       # Swap X/Y
│   ├── survey_xy_tool_reset.pro      # Restore Original
│   ├── survey_xy_tool_save.pro       # Save TXT / Save CSV
│   ├── survey_xy_tool_refresh_table.pro # 动态重建数据表格
│   ├── survey_xy_replot.pro          # 根据当前字段重绘散点图
│   ├── survey_xy_log.pro             # 日志输出与自动滚动
│   ├── survey_read_points.pro        # 读取并解析 TXT / CSV
│   ├── survey_split_fields.pro       # 字段切分（含引号包裹支持）
│   ├── survey_detect_xy.pro          # X / Y 字段自动识别
│   ├── survey_column_numeric.pro     # 判断某列是否为数值列
│   ├── survey_is_number.pro          # 判断字符串是否为合法数字
│   ├── survey_write_points.pro       # 写出 TXT / CSV
│   ├── survey_plot_points.pro        # 直接图形法绘制散点图
│   ├── survey_ascii_text.pro         # 非 ASCII 字符安全显示处理
│   ├── survey_data_dir.pro           # 获取 data 目录作为默认对话框路径
│   └── compile_all.pro               # 一次编译全部源码
├── data/                     # 测试用样例数据
│   ├── sample_points.txt     # 空白分隔、带表头（28 个点、5 列）
│   ├── sample_points.csv     # 逗号分隔、带表头（28 个点、5 列）
│   ├── sample_reordered.csv  # 列顺序打乱，用于验证按字段名识别 X/Y
│   └── sample_noheader.txt   # 空白分隔、无表头（20 个点、3 列）
├── screenshots/              # 程序运行截图
├── outputs/                  # 界面中另存得到的示例结果
├── README.md
└── 项目说明.md
```

---

## 三、运行方法

**环境**：Windows + IDL 8.8（IDL 8.x 均应可用）。

1. 启动 IDL（Workbench 或命令行均可）。
2. 在 IDL 命令行中切换到 `src` 目录并编译全部源码：

```idl
IDL> CD, 'D:\path\to\survey_xy_tool\src'
IDL> .COMPILE compile_all
IDL> COMPILE_ALL
IDL> SURVEY_XY_TOOL
```

也可以直接编译入口程序，其余例程会按需自动编译：

```idl
IDL> CD, 'D:\path\to\survey_xy_tool\src'
IDL> .COMPILE survey_xy_tool
IDL> SURVEY_XY_TOOL
```

3. 程序启动后界面如下：

![程序初始界面](screenshots/00_initial.png)

---

## 四、操作流程

1. 点击 **Open File...**，选择一个 TXT 或 CSV 测量点文件。程序自动识别分隔符、表头与 X/Y 坐标字段，在左侧表格显示数据、右侧绘制散点图，并在底部日志输出读取与识别信息。
2. 如需改用其他字段，可通过 **X field**、**Y field** 两个下拉框重新选择（非数值列、X/Y 相同的选择会被拒绝并记入日志）。
3. 点击 **Swap X/Y** 交换两个字段的整列数据。程序先校验两列均为数值列，交换后刷新表格、散点图，并在日志中给出交换说明。
4. 点击 **Restore Original** 可撤销修改，恢复打开文件时的原始数据。
5. 点击 **Save TXT...** 或 **Save CSV...**，在文件对话框中选择保存位置；程序将当前数据（含表头）按所选格式写出，日志给出保存结果。
6. 点击窗口关闭按钮退出程序。

---

## 五、运行结果

### 1. 读取带表头的 TXT 文件

加载 `data/sample_points.txt`（空白分隔、表头为 `PointID Easting Northing Height Code`），自动识别为 `X = Easting`、`Y = Northing`，表格显示 28 个点、5 个字段，右侧绘制散点图：

![读取 sample_points.txt](screenshots/02_open_sample.png)

### 2. 交换 X / Y 坐标

点击 **Swap X/Y** 后，`Easting` 与 `Northing` 两列数据互换，散点图坐标轴与点位同步变化，日志记录：

```text
Swapped the values of X field [Easting] and Y field [Northing].
```

![交换 X/Y 后](screenshots/03_swapped.png)

### 3. 另存处理结果

点击 **Save TXT...** 保存后日志显示：

```text
Saved 28 points to sample_points_swapped.txt (TXT).
```

输出的 TXT 文件为制表符分隔（前 4 行）：

```text
PointID	Easting	Northing	Height	Code
T01	3500194.517	500277.980	45.200	TRAVERSE
T02	3500221.910	500261.251	46.581	TRAVERSE
T03	3500239.820	500233.928	47.477	TRAVERSE
```

![另存为 TXT](screenshots/04_saved_txt.png)

同样可另存为 CSV（`outputs/sample_points_swapped.csv`）：

```text
PointID,Easting,Northing,Height,Code
T01,3500194.517,500277.980,45.200,TRAVERSE
```

### 4. 列顺序打乱的文件：按字段名自动识别

加载 `data/sample_reordered.csv`（列顺序为 `PointID, Northing, Easting, Height, Code`），程序按字段名正确识别 `X = Easting`、`Y = Northing`，而不是机械取前两列：

![字段重排文件自动识别](screenshots/01_open_reordered.png)

### 5. 无表头文件：自动生成字段名并取前两列数值列

加载 `data/sample_noheader.txt`（无表头、空白分隔、20 行 × 3 列），程序生成字段名 `COL1`、`COL2`、`COL3`，自动取前两个数值列作为 X/Y：

![无表头文件读取](screenshots/08_noheader.png)

### 6. 其他过程截图

| 保存 CSV | 恢复原始数据 |
| --- | --- |
| ![保存 CSV](screenshots/05_saved_csv.png) | ![恢复原始数据](screenshots/06_restored.png) |

| 重新自动识别 X/Y |
| --- |
| ![重新自动识别](screenshots/07_autodetect.png) |

---

## 六、技术流程

```text
选择文件
  │
  ▼
survey_read_points
  ├─ 读入全部行（动态扩容）
  ├─ 跳过空行/注释行，去 BOM
  ├─ 判断分隔符（逗号 > 分号 > 制表符 > 空白）
  ├─ 判断首行是否全为数值 → 表头 / 数据
  └─ 切分字段 → header[ncol]、data[ncol, nrow]
  │
  ▼
survey_detect_xy
  ├─ 识别数值列
  ├─ 按字段名匹配 X/Y（X/Y、E/N、Easting/Northing、Lon/Lat、东坐标/北坐标…）
  └─ 未命中时取前两个数值列
  │
  ▼
survey_xy_tool_refresh_table → 重建 WIDGET_TABLE 并填充数据
survey_xy_replot → survey_plot_points → 绘制散点图（PLOT, PSYM=4）
  │
  ├─ Swap X/Y：survey_column_numeric 校验 → 整列交换 → 刷新表格与图
  ├─ Restore Original：恢复原始数据 → 重新自动识别 → 刷新
  └─ Save TXT/CSV：survey_write_points → 写表头 + 数据行
```

### 界面与数据组织

- 主界面由 `WIDGET_BASE`（列布局）组织：顶部按钮行、字段选择行、中部左右分栏（左表格 + 右绘图区）、底部只读日志文本框。
- 界面状态保存在自定义结构 `stash` 中，并通过顶层 Widget 的 `UVALUE` 传递；数据、字段名和日志使用指针（`PTR_NEW`）保存，避免 IDL 按值传参带来的大数组拷贝；事件分发中使用 `GET_UVALUE`/`SET_UVALUE ... /NO_COPY` 提升效率。
- 表格使用 `WIDGET_TABLE`，由于控件创建后行列数固定，每次数据变化时销毁并重建；散点图使用 `WIDGET_DRAW` 的直接图形窗口，通过 `PLOT`、`XYOUTS`、`DEVICE`、`LOADCT` 控制颜色与坐标轴。
- 主程序在显式 `WIDGET_EVENT` 循环中等待事件并调用 `SURVEY_XY_TOOL_EVENT` 分发，关闭窗口后循环退出。

### 文件格式兼容

- 支持 `.txt`（空白/制表符分隔）与 `.csv`（逗号分号分隔）。
- CSV 字段支持双引号包裹，引号内的分隔符不会被误切分。
- 首行若全部字段都是数字，则视为无表头；否则视为表头。
- 保存 TXT 使用制表符分隔并带表头；保存 CSV 使用逗号分隔并带表头；写出时逐列 `strtrim`，保持原始数值字符串格式。

---

## 七、样例与输出文件

| 文件 | 说明 |
| --- | --- |
| `data/sample_points.txt` | 28 个点、5 列，空白分隔，带表头（`Easting`/`Northing`） |
| `data/sample_points.csv` | 同上内容，逗号分隔 |
| `data/sample_reordered.csv` | 列顺序打乱，验证按字段名自动识别 |
| `data/sample_noheader.txt` | 20 个点、3 列，无表头，验证生成 `COL1..COLn` |
| `outputs/sample_points_swapped.txt` | 界面另存得到的交换后 TXT（制表符分隔） |
| `outputs/sample_points_swapped.csv` | 界面另存得到的交换后 CSV（逗号分隔） |

---

## 八、开发中发现的问题与处理

1. **IDL 中 `NOT` 对 BYTE 类型的行为**：在复合表达式/赋值中 `NOT 1B` 得到的是按位取反后的 `254`（非零仍为真），而单条件 `IF NOT h` 才是逻辑取反。因此判断 BYTE 标志时统一改用 `eq 0` / `eq 1` 写法，避免交换校验静默失效。
2. **`DIALOG_PICKFILE` 返回空字符串**：用户取消选择时直接返回，不弹错误。
3. **Widget 表格行列数固定**：`WIDGET_TABLE` 创建后不能通过 `SET_VALUE` 改变行列数，因此在每次数据更新时销毁并重建，并按各列最长文本估算 `COLUMN_WIDTHS`，保证 5 列数据在 560 像素宽度内清晰显示。
4. **坐标轴标签重叠**：默认科学计数法在 7 位坐标值下会互相重叠，改为根据坐标范围计算小数位数，使用 `F10.n` 格式并通过 `XTICKFORMAT`/`YTICKFORMAT` 固定为 4 个刻度。
5. **中文显示**：经典 Widget 与 Hershey 字体不支持中文，界面显示前调用 `survey_ascii_text` 把非 ASCII 字符替换为 `?`，同时保持内存数据与写出的文件原样不变；日志与表格列名均做此处理，避免乱码。
6. **保存覆盖确认**：写文件对话框开启 `OVERWRITE_PROMPT=1`，覆盖已有文件时由 IDL 弹出确认框，确认后才覆盖。

---

## 九、后续可扩展方向

- 增加带坐标单位（米/度）与坐标系说明的输入选项；
- 支持按点号筛选、分组着色；
- 在散点图上增加点号标注、比例尺/指北针；
- 支持导出 EPS/PNG 图像或 PDF 报告；
- 增加 Excel（`.xlsx`）读取（需要额外库，超出本次课程范围）。

---

*本仓库为课程案例综合试验提交成果，源码均带中文注释，便于阅读与复现。*
