;+
; NAME:
;   SURVEY_ASCII_TEXT
;
; PURPOSE:
;   把字符串中的非 ASCII 字符（包括不可见控制字符）替换为 '?'。
;   经典 Widget 与绘图使用 Hershey 字体，无法显示中文；日志、标题和坐标轴标签
;   在显示前先经过本函数处理，避免出现乱码。
;
; CALLING SEQUENCE:
;   result = SURVEY_ASCII_TEXT(s)
;-
function survey_ascii_text, s
  compile_opt idl2

  if n_elements(s) eq 0 then return, ''
  t = strtrim(s, 2)
  if t eq '' then return, ''
  b = byte(t)
  idx = where((b lt 32) OR (b gt 126), cnt)
  if cnt eq 0 then return, t
  b[idx] = 63B            ; '?' 的 ASCII 码
  return, string(b)
end
