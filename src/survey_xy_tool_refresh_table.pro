;+
; 刷新表格内容、列标题和字段下拉列表（显示前把非 ASCII 字符替换为 '?'）
;-
pro survey_xy_tool_refresh_table, stash
  compile_opt idl2

  work = *(stash.p_work)
  head = *(stash.p_head)
  dims = size(work, /DIMENSIONS)
  ncol = dims[0]
  nrow = n_elements(work) / ncol

  ; 表格显示文本：非 ASCII 字符替换，保证经典字体下不乱码
  disp = strarr(ncol, nrow)
  for i = 0L, nrow - 1 do begin
    for j = 0L, ncol - 1 do begin
      disp[j, i] = survey_ascii_text(work[j, i])
    endfor
  endfor

  labels = strarr(ncol)
  for j = 0L, ncol - 1 do labels[j] = survey_ascii_text(head[j])

  ; 根据每列最长文本估算合适的列宽，避免数值显示拥挤
  widths = intarr(ncol)
  for j = 0L, ncol - 1 do begin
    mx = strlen(labels[j])
    for i = 0L, nrow - 1 do begin
      l = strlen(disp[j, i])
      if l gt mx then mx = l
    endfor
    w = (mx + 2) * 8
    if w lt 70 then w = 70
    if w gt 180 then w = 180
    widths[j] = w
  endfor

  ; WIDGET_TABLE 创建后行列数固定，因此每次刷新时按当前行列数重建表格
  widget_control, stash.table, /DESTROY
  table = widget_table(stash.tbase, VALUE=disp, COLUMN_LABELS=labels, $
                       COLUMN_WIDTHS=widths, $
                       /SCROLL, SCR_XSIZE=560, SCR_YSIZE=360, $
                       /RESIZEABLE_COLUMNS, UNAME='table')
  stash.table = table
  widget_control, stash.dropx, SET_VALUE=labels
  widget_control, stash.dropy, SET_VALUE=labels
end
