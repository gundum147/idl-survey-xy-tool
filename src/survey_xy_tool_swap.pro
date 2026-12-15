;+
; “Swap X/Y” 按钮：交换当前 X、Y 两个字段整列的数据，并刷新表格与散点图
;-
pro survey_xy_tool_swap, stash
  compile_opt idl2

  if stash.has_data eq 0 then begin
    survey_xy_log, stash, 'No data loaded. Open a file first.'
    return
  endif

  work = *(stash.p_work)
  head = *(stash.p_head)
  xc = stash.xcol
  yc = stash.ycol

  if xc eq yc then begin
    survey_xy_log, stash, 'X and Y are the same field; nothing to swap.'
    return
  endif
  if (survey_column_numeric(work, xc) eq 0) || (survey_column_numeric(work, yc) eq 0) then begin
    survey_xy_log, stash, 'Swap failed: the selected X or Y field is not numeric.'
    return
  endif

  ; 借助临时变量交换两列数据
  tmp = work[xc, *]
  work[xc, *] = work[yc, *]
  work[yc, *] = tmp
  *(stash.p_work) = work

  survey_xy_tool_refresh_table, stash
  widget_control, stash.dropx, SET_DROPLIST_SELECT=stash.xcol
  widget_control, stash.dropy, SET_DROPLIST_SELECT=stash.ycol

  survey_xy_log, stash, 'Swapped the values of X field [' + survey_ascii_text(head[xc]) + $
                  '] and Y field [' + survey_ascii_text(head[yc]) + '].'
  survey_xy_replot, stash
end
