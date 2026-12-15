;+
; NAME:
;   SURVEY_SPLIT_FIELDS
;
; PURPOSE:
;   按指定分隔符把一行文本切分为字段字符串数组。
;   支持空白、制表符、逗号、分号；逗号/分号模式下支持双引号包裹的字段。
;
; CALLING SEQUENCE:
;   result = SURVEY_SPLIT_FIELDS(line, delim)
;
; INPUTS:
;   line  : 一行文本
;   delim : 分隔符类型：'ws'（空白）、'tab'、','、';'
;-
function survey_split_fields, line, delim
  compile_opt idl2

  s = strtrim(line, 2)
  if s eq '' then return, ['']

  ; 空白分隔：连续的空格/制表符视为一个分隔符
  if delim eq 'ws' then begin
    return, strsplit(s, '[ ' + string(9b) + ']+', /REGEX, /EXTRACT)
  endif
  ; 制表符分隔
  if delim eq 'tab' then begin
    return, strsplit(s, string(9b) + '+', /REGEX, /EXTRACT)
  endif

  ; 逗号 / 分号分隔：逐字符扫描，支持双引号包裹（引号内的分隔符不切分）
  n = strlen(s)
  fields = strarr(64)
  nf = 0L
  tok = ''
  inq = 0B
  for i = 0L, n - 1 do begin
    ch = strmid(s, i, 1)
    if ch eq '"' then begin
      inq = 1 - inq
    endif else if (ch eq delim) && (inq eq 0) then begin
      if nf ge n_elements(fields) then fields = [fields, strarr(64)]
      fields[nf] = strtrim(tok, 2)
      nf = nf + 1
      tok = ''
    endif else begin
      tok = tok + ch
    endelse
  endfor
  if nf ge n_elements(fields) then fields = [fields, strarr(64)]
  fields[nf] = strtrim(tok, 2)
  nf = nf + 1
  return, fields[0:nf-1]
end
