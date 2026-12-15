;+
; NAME:
;   SURVEY_WRITE_POINTS
;
; PURPOSE:
;   将当前工作数据（所有字段）按表头 + 数据行的形式写入 TXT 或 CSV 文件。
;
; CALLING SEQUENCE:
;   SURVEY_WRITE_POINTS, filename, header, data, delim, OK=ok, MSG=msg
;
; INPUTS:
;   filename : 输出文件名
;   header   : STRING[ncols] 字段名
;   data     : STRING[ncols, nrows] 数据表
;   delim    : 'tab'（TXT 制表符分隔）、','（CSV）或 ';'
;-
pro survey_write_points, filename, header, data, delim, ok=ok, msg=msg
  compile_opt idl2

  ok = 0
  msg = ''

  if n_elements(filename) eq 0 then begin
    msg = 'No output file name was given.'
    return
  endif
  fname = strtrim(filename, 2)

  dims = size(data, /DIMENSIONS)
  if n_elements(dims) lt 2 then begin
    msg = 'No data to write.'
    return
  endif
  ncol = dims[0]
  nrow = n_elements(data) / ncol

  ; 输出分隔符
  if delim eq ',' then sep = ',' $
  else if delim eq ';' then sep = ';' $
  else sep = string(9b)          ; 制表符

  openw, lun, fname, /GET_LUN, ERROR=err
  if err ne 0 then begin
    msg = 'Cannot open the output file for writing.'
    return
  endif

  ; ---------- 1. 写表头行 ----------
  if n_elements(header) eq ncol then begin
    hl = strarr(ncol)
    for j = 0L, ncol - 1 do hl[j] = strtrim(header[j], 2)
    printf, lun, strjoin(hl, sep)
  endif

  ; ---------- 2. 写数据行 ----------
  for i = 0L, nrow - 1 do begin
    row = strarr(ncol)
    for j = 0L, ncol - 1 do row[j] = strtrim(data[j, i], 2)
    printf, lun, strjoin(row, sep)
  endfor

  free_lun, lun
  ok = 1

  if delim eq ',' then kind = 'CSV' $
  else if delim eq ';' then kind = 'semicolon-delimited' $
  else kind = 'TXT'
  msg = 'Saved ' + strtrim(nrow, 2) + ' points to ' + $
        survey_ascii_text(file_basename(fname)) + ' (' + kind + ').'
end
