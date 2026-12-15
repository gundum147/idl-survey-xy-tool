;+
; NAME:
;   SURVEY_PLOT_POINTS
;
; PURPOSE:
;   在指定的 draw 控件窗口内绘制扫描点二维散点图，或在 /EMPTY 时显示提示文字。
;   使用经典直接图形（PLOT / XYOUTS），白底黑字。
;
; CALLING SEQUENCE:
;   SURVEY_PLOT_POINTS, win, x, y, xname, yname, xs, ys [, /EMPTY] [, NOTICE=...]
;
; INPUTS:
;   win, x, y     : 绘图窗口号与坐标向量
;   xname, yname  : 坐标轴标题
;   xs, ys        : draw 控件像素尺寸
;-
pro survey_plot_points, win, x, y, xname, yname, xs, ys, empty=empty, notice=notice
  compile_opt idl2

  ; 切换到该 draw 控件的窗口，设置黑白颜色表
  wset, win
  device, decomposed=0
  loadct, 0, /SILENT
  erase, 255

  ; 需要显示提示文字时，直接在窗口中部输出
  if keyword_set(empty) then begin
    if n_elements(notice) eq 0 then notice = 'No data to plot.'
    xyouts, xs * 0.5, ys * 0.5, strtrim(notice, 2), /DEVICE, ALIGNMENT=0.5, $
            CHARSIZE=0.9, COLOR=0
    return
  endif

  n = n_elements(x)
  if (n eq 0) || (n_elements(y) eq 0) then return

  ; ---------- 计算数据范围并留 5% 的边距 ----------
  xmin = min(x, MAX=xmax)
  ymin = min(y, MAX=ymax)
  if xmax eq xmin then begin
    dx = abs(xmin) * 0.05
    if dx eq 0 then dx = 1.0d
    xmin = xmin - dx
    xmax = xmax + dx
  endif else begin
    dx = (xmax - xmin) * 0.05
    xmin = xmin - dx
    xmax = xmax + dx
  endelse
  if ymax eq ymin then begin
    dy = abs(ymin) * 0.05
    if dy eq 0 then dy = 1.0d
    ymin = ymin - dy
    ymax = ymax + dy
  endif else begin
    dy = (ymax - ymin) * 0.05
    ymin = ymin - dy
    ymax = ymax + dy
  endelse

  ; ---------- 根据坐标范围选择标签小数位数，避免科学计数法标签重叠 ----------
  xr = xmax - xmin
  yr = ymax - ymin
  if xr gt 0 then xdec = fix(3 - floor(alog10(xr))) else xdec = 1
  if yr gt 0 then ydec = fix(3 - floor(alog10(yr))) else ydec = 1
  xdec = xdec > 0 < 4
  ydec = ydec > 0 < 4
  fmtx = '(F10.' + strtrim(string(xdec), 2) + ')'
  fmty = '(F10.' + strtrim(string(ydec), 2) + ')'

  ; ---------- 绘制散点图 ----------
  ; POSITION 为绘图区在 draw 控件内的归一化位置，四周留出标题与坐标轴文字的空间
  pos = [0.15, 0.16, 0.95, 0.87]
  plot, x, y, PSYM=4, SYMSIZE=0.75, POSITION=pos, $
        XRANGE=[xmin, xmax], YRANGE=[ymin, ymax], XSTYLE=1, YSTYLE=1, $
        XTICKFORMAT=fmtx, YTICKFORMAT=fmty, XTICKS=4, YTICKS=4, $
        BACKGROUND=255, COLOR=0, CHARSIZE=0.85, $
        TITLE='Survey Points XY Scatter (N = ' + strtrim(n, 2) + ')', $
        XTITLE=xname, YTITLE=yname
end
