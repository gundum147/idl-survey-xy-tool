;+
; NAME:
;   SURVEY_XY_TOOL_EVENT
;
; PURPOSE:
;   主界面的 Widget 事件分发程序。根据被操作控件的 UNAME 调用相应处理过程。
;
; CALLING SEQUENCE:
;   SURVEY_XY_TOOL_EVENT, ev
;-
pro survey_xy_tool_event, ev
  compile_opt idl2

  ; 取出界面状态结构（NO_COPY 避免大结构拷贝；处理结束后再写回）
  widget_control, ev.top, GET_UVALUE=stash, /NO_COPY
  if n_elements(stash) eq 0 then return

  uname = widget_info(ev.id, /UNAME)

  case uname of
    'open':       survey_xy_tool_open, stash
    'autodetect': survey_xy_tool_autodetect, stash
    'dropx':      survey_xy_tool_pickcol, stash, 0, ev.index
    'dropy':      survey_xy_tool_pickcol, stash, 1, ev.index
    'swap':       survey_xy_tool_swap, stash
    'reset':      survey_xy_tool_reset, stash
    'savetxt':    survey_xy_tool_save, stash, 'txt'
    'savecsv':    survey_xy_tool_save, stash, 'csv'
  endcase

  widget_control, ev.top, SET_UVALUE=stash, /NO_COPY
end
