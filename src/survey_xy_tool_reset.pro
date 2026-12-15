;+
; “Restore Original” 按钮：丢弃当前修改，恢复打开文件时的原始数据
;-
pro survey_xy_tool_reset, stash
  compile_opt idl2

  if stash.has_data eq 0 then begin
    survey_xy_log, stash, 'No data loaded. Open a file first.'
    return
  endif

  ; 恢复原始数据
  *(stash.p_work) = *(stash.p_orig)
  head = *(stash.p_head)
  work = *(stash.p_work)

  survey_xy_tool_refresh_table, stash

  ; 用原始数据重新自动识别字段
  survey_detect_xy, head, work, xc, yc, ok=ok, msg=msg
  if ok then begin
    stash.xcol = xc
    stash.ycol = yc
  endif
  ncol = n_elements(head)
  if (stash.xcol ge 0) && (stash.xcol lt ncol) then $
    widget_control, stash.dropx, SET_DROPLIST_SELECT=stash.xcol
  if (stash.ycol ge 0) && (stash.ycol lt ncol) then $
    widget_control, stash.dropy, SET_DROPLIST_SELECT=stash.ycol

  survey_xy_log, stash, 'Restored the original data loaded from the file.'
  survey_xy_replot, stash
end
