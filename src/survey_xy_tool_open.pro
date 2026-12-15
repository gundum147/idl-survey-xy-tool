;+
; “Open File...” 按钮：选择文件 -> 读取 -> 刷新界面 -> 自动识别 XY -> 绘图
;-
pro survey_xy_tool_open, stash
  compile_opt idl2

  ; 默认目录：已加载文件所在目录，否则为工程 data 目录
  defdir = survey_data_dir()
  if stash.fname ne '' then begin
    d = file_dirname(stash.fname)
    if file_test(d, /DIRECTORY) then defdir = d
  endif

  ; 文件类型过滤器（第一行为模式，第二行为显示说明）
  filters = [['*.txt;*.csv', '*.txt', '*.csv', '*.*'], $
             ['Survey point files (TXT/CSV)', 'Text files (*.txt)', $
              'CSV files (*.csv)', 'All files (*.*)']]

  file = dialog_pickfile(/READ, /MUST_EXIST, TITLE='Select a survey point file', $
                         FILTER=filters, PATH=defdir, DIALOG_PARENT=stash.top)
  if file eq '' then return

  ; 读取文件
  survey_read_points, file, header, data, ok=ok, msg=msg
  if ok eq 0 then begin
    survey_xy_log, stash, 'Open failed: ' + survey_ascii_text(msg)
    return
  endif

  ; 保存原始数据与当前工作数据
  *(stash.p_orig) = data
  *(stash.p_work) = data
  *(stash.p_head) = header
  stash.fname = file
  stash.has_data = 1B

  ; 刷新表格与下拉列表
  survey_xy_tool_refresh_table, stash

  ; 自动识别 X、Y 字段
  survey_detect_xy, header, data, xc, yc, ok=dok, msg=dmsg
  if dok then begin
    stash.xcol = xc
    stash.ycol = yc
  endif else begin
    stash.xcol = 0
    stash.ycol = 1
  endelse
  widget_control, stash.dropx, SET_DROPLIST_SELECT=stash.xcol
  widget_control, stash.dropy, SET_DROPLIST_SELECT=stash.ycol

  ; 输出处理日志
  survey_xy_log, stash, 'Opened: ' + survey_ascii_text(file_basename(file))
  survey_xy_log, stash, survey_ascii_text(msg)
  if dok then begin
    survey_xy_log, stash, survey_ascii_text(dmsg)
  endif else begin
    survey_xy_log, stash, 'Auto-detect failed: ' + survey_ascii_text(dmsg) + $
                    ' Select X and Y fields manually.'
  endelse

  ; 绘制散点图
  survey_xy_replot, stash
end
