;+
; NAME:
;   SURVEY_XY_LOG
;
; PURPOSE:
;   向界面底部的日志文本框中追加一行信息，并自动保留最近 400 行。
;
; CALLING SEQUENCE:
;   SURVEY_XY_LOG, stash, message
;-
pro survey_xy_log, stash, message
  compile_opt idl2

  log = *(stash.p_log)
  log = [log, strtrim(message, 2)]
  n = n_elements(log)
  if n gt 400 then log = log[n-400:n-1]
  *(stash.p_log) = log
  widget_control, stash.status, SET_VALUE=log
  ; 日志文本框高度为 6 行，追加后自动滚动到底部，保证最新信息可见
  top = n - 5
  if top lt 0 then top = 0
  widget_control, stash.status, SET_TEXT_TOP_LINE=top
end
