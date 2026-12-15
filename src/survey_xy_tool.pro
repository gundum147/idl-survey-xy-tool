;+
; NAME:
;   SURVEY_XY_TOOL
;
; PURPOSE:
;   外业测量点坐标转换与图形化展示工具（IDL Widget 图形界面主程序）。
;   功能：
;     1) 读取 TXT / CSV 格式的测量点文件，自动识别分隔符与表头；
;     2) 自动识别或手动指定 X、Y 坐标字段；
;     3) 交换 X、Y 坐标列的数据，并可一键恢复原始数据；
;     4) 在界面右侧绘制测量点二维散点图；
;     5) 将处理后的坐标数据另存为 TXT 或 CSV 文件。
;
; CALLING SEQUENCE:
;   SURVEY_XY_TOOL
;
; NOTES:
;   - 运行前需编译 src 目录下的全部 .pro 文件，或在 IDL 中执行：
;       CD, '<src 目录>'
;       .COMPILE compile_all
;       COMPILE_ALL
;       SURVEY_XY_TOOL
;   - 界面与图形文字使用英文：IDL 经典 Widget 的 Hershey 字体不支持中文，
;     因此日志与表格中的非 ASCII 字符在显示前会被替换为 '?'，原始数据不受影响。
;-
pro survey_xy_tool
  compile_opt idl2

  ; ============================================================
  ; 1. 创建顶层容器与操作按钮行
  ; ============================================================
  top = widget_base(/COLUMN, TITLE='Survey XY Coordinate Tool', SPACE=6)

  bar = widget_base(top, /ROW, /ALIGN_LEFT, SPACE=2)
  open_btn   = widget_button(bar, VALUE='Open File...',      UNAME='open')
  detect_btn = widget_button(bar, VALUE='Auto Detect XY',    UNAME='autodetect')
  swap_btn   = widget_button(bar, VALUE='Swap X/Y',          UNAME='swap')
  reset_btn  = widget_button(bar, VALUE='Restore Original',  UNAME='reset')
  save_txt   = widget_button(bar, VALUE='Save TXT...',       UNAME='savetxt')
  save_csv   = widget_button(bar, VALUE='Save CSV...',       UNAME='savecsv')

  ; ============================================================
  ; 2. X / Y 坐标字段选择行
  ; ============================================================
  selbar = widget_base(top, /ROW, /ALIGN_LEFT, SPACE=4)
  lbl_x = widget_label(selbar, VALUE='X field:')
  dropx = widget_droplist(selbar, VALUE=['Column 01', 'Column 02'], UNAME='dropx')
  lbl_y = widget_label(selbar, VALUE='    Y field:')
  dropy = widget_droplist(selbar, VALUE=['Column 01', 'Column 02'], UNAME='dropy')

  ; ============================================================
  ; 3. 中部主区域：左侧数据表格 + 右侧绘图区
  ; ============================================================
  main = widget_base(top, /ROW, /ALIGN_TOP, SPACE=8)

  ; 数据表格容器：加载数据后按实际行列数重建表格（WIDGET_TABLE 创建后行列数固定）
  tbase = widget_base(main, /COLUMN, SPACE=0)
  table = widget_table(tbase, VALUE=[['--', '--']], $
                       COLUMN_LABELS=['COL1', 'COL2'], $
                       /SCROLL, SCR_XSIZE=560, SCR_YSIZE=360, $
                       /RESIZEABLE_COLUMNS, UNAME='table')

  ; 散点图绘图区（直接图形绘制到该窗口中）
  draw = widget_draw(main, XSIZE=520, YSIZE=360, UNAME='draw')

  ; ============================================================
  ; 4. 底部日志文本框（只读，可滚动）
  ; ============================================================
  status = widget_text(top, VALUE=['Ready. Open a survey point file (.txt or .csv) to begin.'], $
                       XSIZE=124, YSIZE=6, /SCROLL, UNAME='status')

  ; ============================================================
  ; 5. 创建占位数据、显示窗口并初始化绘图区
  ; ============================================================
  widget_control, top, /REALIZE
  widget_control, draw, GET_VALUE=draw_win

  ; 初始字段选择：X 为第 1 列，Y 为第 2 列
  widget_control, dropx, SET_DROPLIST_SELECT=0
  widget_control, dropy, SET_DROPLIST_SELECT=1

  device, decomposed=0
  loadct, 0, /SILENT
  survey_plot_points, draw_win, 0.0d, 0.0d, '', '', 520, 365, /EMPTY, $
                      NOTICE='Open a survey point file to draw the scatter plot'

  ; 指针保存当前数据（work）、原始数据（orig）、字段名（head）与日志（log）
  init_data = [['--', '--']]
  p_orig = ptr_new(init_data)
  p_work = ptr_new(init_data)
  p_head = ptr_new(['COL1', 'COL2'])
  p_log  = ptr_new(['Ready. Open a survey point file (.txt or .csv) to begin.'])

  ; 界面状态结构，通过顶层 Widget 的 UVALUE 传递给事件处理程序
  stash = {top:top, tbase:tbase, table:table, draw:draw, drawwin:draw_win, status:status, $
           dropx:dropx, dropy:dropy, p_orig:p_orig, p_work:p_work, $
           p_head:p_head, p_log:p_log, xcol:0L, ycol:1L, has_data:0B, fname:''}
  widget_control, top, SET_UVALUE=stash

  ; ============================================================
  ; 6. 事件循环：不断接收事件并交给事件分发程序处理，
  ;    直到主窗口被关闭（WIDGET_INFO 返回无效 ID）
  ; ============================================================
  while widget_info(top, /VALID_ID) ne 0 do begin
    ev = widget_event(top)
    if widget_info(top, /VALID_ID) eq 0 then break
    survey_xy_tool_event, ev
  endwhile
end
