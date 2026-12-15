;+
; X / Y 字段下拉列表选择事件：校验字段为数值列且两列不相同，然后重绘
;   which = 0 表示 X 字段，which = 1 表示 Y 字段
;-
pro survey_xy_tool_pickcol, stash, which, idx
  compile_opt idl2

  if stash.has_data eq 0 then return

  work = *(stash.p_work)
  head = *(stash.p_head)
  dims = size(work, /DIMENSIONS)
  ncol = dims[0]
  if (idx lt 0) || (idx ge ncol) then return

  if which eq 0 then begin
    ; 选择 X 字段
    if idx eq stash.ycol then begin
      survey_xy_log, stash, 'X and Y must be different fields. Kept the previous X field.'
      widget_control, stash.dropx, SET_DROPLIST_SELECT=stash.xcol
      return
    endif
    if survey_column_numeric(work, idx) eq 0 then begin
      survey_xy_log, stash, 'Field [' + survey_ascii_text(head[idx]) + $
                      '] is not numeric and cannot be used as X.'
      widget_control, stash.dropx, SET_DROPLIST_SELECT=stash.xcol
      return
    endif
    stash.xcol = idx
    survey_xy_log, stash, 'X field set to [' + survey_ascii_text(head[idx]) + '].'
  endif else begin
    ; 选择 Y 字段
    if idx eq stash.xcol then begin
      survey_xy_log, stash, 'X and Y must be different fields. Kept the previous Y field.'
      widget_control, stash.dropy, SET_DROPLIST_SELECT=stash.ycol
      return
    endif
    if survey_column_numeric(work, idx) eq 0 then begin
      survey_xy_log, stash, 'Field [' + survey_ascii_text(head[idx]) + $
                      '] is not numeric and cannot be used as Y.'
      widget_control, stash.dropy, SET_DROPLIST_SELECT=stash.ycol
      return
    endif
    stash.ycol = idx
    survey_xy_log, stash, 'Y field set to [' + survey_ascii_text(head[idx]) + '].'
  endelse

  survey_xy_replot, stash
end
