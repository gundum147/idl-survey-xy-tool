;+
; “Auto Detect XY” 按钮：按字段名或前两个数值列自动识别 X、Y 字段
;-
pro survey_xy_tool_autodetect, stash
  compile_opt idl2

  if stash.has_data eq 0 then begin
    survey_xy_log, stash, 'No data loaded. Open a file first.'
    return
  endif

  survey_detect_xy, *(stash.p_head), *(stash.p_work), xc, yc, ok=ok, msg=msg
  if ok eq 0 then begin
    survey_xy_log, stash, 'Auto-detect failed: ' + survey_ascii_text(msg)
    return
  endif

  stash.xcol = xc
  stash.ycol = yc
  widget_control, stash.dropx, SET_DROPLIST_SELECT=xc
  widget_control, stash.dropy, SET_DROPLIST_SELECT=yc
  survey_xy_log, stash, survey_ascii_text(msg)
  survey_xy_replot, stash
end
