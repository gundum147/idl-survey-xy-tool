;+
; NAME:
;   SURVEY_IS_NUMBER
;
; PURPOSE:
;   判断一个字符串是否是合法的十进制/科学计数法数字。
;   用于区分数值列与文本列，并校验坐标值。
;
; CALLING SEQUENCE:
;   result = SURVEY_IS_NUMBER(s)
;-
function survey_is_number, s
  compile_opt idl2

  t = strtrim(s, 2)
  if t eq '' then return, 0

  ; 合法形式：可选正负号 + 整数/小数 + 可选指数部分
  pat = '^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)([eEdD][+-]?[0-9]+)?$'
  return, stregex(t, pat) ge 0
end
