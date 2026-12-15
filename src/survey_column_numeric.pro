;+
; NAME:
;   SURVEY_COLUMN_NUMERIC
;
; PURPOSE:
;   判断数据表的某一列是否为数值列：允许少量空格，但非空字段必须全部是合法数字，
;   并且至少有一个有效数字。
;
; CALLING SEQUENCE:
;   result = SURVEY_COLUMN_NUMERIC(data, col)
;
; INPUTS:
;   data : STRING[ncols, nrows]，数据表
;   col  : 列号（0 起）
;-
function survey_column_numeric, data, col
  compile_opt idl2

  dims = size(data, /DIMENSIONS)
  ncol = dims[0]
  if (col lt 0) || (col ge ncol) then return, 0B

  nrow = n_elements(data) / ncol
  nvalid = 0L
  bad = 0B
  for i = 0L, nrow - 1 do begin
    cell = strtrim(data[col, i], 2)
    if cell ne '' then begin
      if survey_is_number(cell) then begin
        nvalid = nvalid + 1
      endif else begin
        bad = 1B
      endelse
    endif
  endfor
  return, (bad eq 0) && (nvalid gt 0)
end
