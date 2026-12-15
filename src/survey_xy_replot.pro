;+
; NAME:
;   SURVEY_XY_REPLOT
;
; PURPOSE:
;   根据当前工作数据和 X/Y 字段选择，把有效坐标点绘制到绘图区。
;   只有一个点或坐标范围为零时自动扩展坐标范围；无有效点时在绘图区显示提示。
;
; CALLING SEQUENCE:
;   SURVEY_XY_REPLOT, stash
;
; NOTES:
;   stash 为界面状态结构（含 drawwin、p_work、p_head、xcol、ycol 等字段）。
;-
pro survey_xy_replot, stash
  compile_opt idl2

  ; 没有数据或未选择字段时，清空绘图区并显示提示
  if stash.has_data eq 0 then begin
    survey_plot_points, stash.drawwin, 0.0d, 0.0d, '', '', 520, 365, /EMPTY, $
                        NOTICE='Open a survey point file to draw the scatter plot'
    return
  endif
  if (stash.xcol lt 0) || (stash.ycol lt 0) then begin
    survey_plot_points, stash.drawwin, 0.0d, 0.0d, '', '', 520, 365, /EMPTY, $
                        NOTICE='Select the X and Y fields to draw the scatter plot'
    return
  endif

  work = *(stash.p_work)
  head = *(stash.p_head)
  dims = size(work, /DIMENSIONS)
  ncol = dims[0]
  nrow = n_elements(work) / ncol

  if (stash.xcol ge ncol) || (stash.ycol ge ncol) then begin
    survey_plot_points, stash.drawwin, 0.0d, 0.0d, '', '', 520, 365, /EMPTY, $
                        NOTICE='Selected field is out of range'
    return
  endif

  ; ---------- 选出 X、Y 都是合法数字的点 ----------
  xv = dblarr(nrow)
  yv = dblarr(nrow)
  cnt = 0L
  for i = 0L, nrow - 1 do begin
    sx = strtrim(work[stash.xcol, i], 2)
    sy = strtrim(work[stash.ycol, i], 2)
    if survey_is_number(sx) && survey_is_number(sy) then begin
      xv[cnt] = double(sx)
      yv[cnt] = double(sy)
      cnt = cnt + 1
    endif
  endfor

  if cnt eq 0 then begin
    survey_plot_points, stash.drawwin, 0.0d, 0.0d, '', '', 520, 365, /EMPTY, $
                        NOTICE='No valid numeric X/Y pairs were found'
    return
  endif
  xv = xv[0:cnt-1]
  yv = yv[0:cnt-1]

  xname = 'X: ' + survey_ascii_text(head[stash.xcol])
  yname = 'Y: ' + survey_ascii_text(head[stash.ycol])
  survey_plot_points, stash.drawwin, xv, yv, xname, yname, 520, 365
end
