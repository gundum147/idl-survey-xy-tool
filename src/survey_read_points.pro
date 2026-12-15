;+
; NAME:
;   SURVEY_READ_POINTS
;
; PURPOSE:
;   读取 TXT 或 CSV 格式的测量点文件，自动判断分隔符（逗号/分号/制表符/空白）
;   和是否存在表头，返回字段名数组与字符串二维数据数组。
;
; CALLING SEQUENCE:
;   SURVEY_READ_POINTS, filename, header, data, OK=ok, MSG=msg
;
; OUTPUT:
;   header : STRING[ncols]，字段名（无表头时自动生成 COL1、COL2 ...）
;   data   : STRING[ncols, nrows]，data[列, 行] 为去空白后的字段字符串
;   OK     : 1 表示读取成功，0 表示失败
;   MSG    : 读取结果说明或错误信息
;-
pro survey_read_points, filename, header, data, ok=ok, msg=msg
  compile_opt idl2

  ok = 0
  header = ['COL1', 'COL2']
  data = strarr(2, 1)
  msg = ''

  if n_elements(filename) eq 0 then begin
    msg = 'No file name was given.'
    return
  endif
  fname = strtrim(filename, 2)
  if file_test(fname, /REGULAR) eq 0 then begin
    msg = 'File not found: ' + survey_ascii_text(file_basename(fname))
    return
  endif

  ; ---------- 1. 逐行读入文件 ----------
  openr, lun, fname, /GET_LUN, ERROR=err
  if err ne 0 then begin
    msg = 'Cannot open the file.'
    return
  endif

  cap = 2000L
  raw = strarr(cap)
  nraw = 0L
  while not eof(lun) do begin
    line = ''
    readf, lun, line
    if nraw ge cap then begin
      cap = cap * 2
      raw2 = strarr(cap)
      raw2[0:nraw-1] = raw[0:nraw-1]
      raw = raw2
    endif
    raw[nraw] = line
    nraw = nraw + 1
  endwhile
  free_lun, lun

  if nraw eq 0 then begin
    msg = 'The file is empty.'
    return
  endif
  raw = raw[0:nraw-1]

  ; ---------- 2. 跳过空行与注释行（# 或 // 开头），去除 UTF-8 BOM ----------
  clean = strarr(nraw)
  nclean = 0L
  for i = 0L, nraw - 1 do begin
    line = raw[i]
    if i eq 0 then begin
      b = byte(line)
      if n_elements(b) ge 3 then begin
        if (b[0] eq 239) && (b[1] eq 187) && (b[2] eq 191) then line = strmid(line, 3)
      endif
    endif
    s = strtrim(line, 2)
    keep = 1B
    if s eq '' then keep = 0B
    if keep then begin
      if strmid(s, 0, 1) eq '#' then keep = 0B
      if strmid(s, 0, 2) eq '//' then keep = 0B
    endif
    if keep then begin
      clean[nclean] = s
      nclean = nclean + 1
    endif
  endfor

  if nclean eq 0 then begin
    msg = 'No data lines were found in the file.'
    return
  endif
  clean = clean[0:nclean-1]

  ; ---------- 3. 根据第一行内容判断分隔符 ----------
  first = clean[0]
  b = byte(first)
  ncomma = total(b eq 44)       ; ','
  ntab   = total(b eq 9)        ; 制表符
  nsemi  = total(b eq 59)       ; ';'
  delim = 'ws'                  ; 默认空白分隔
  if ncomma gt 0 then delim = ',' $
  else if nsemi gt 0 then delim = ';' $
  else if ntab gt 0 then delim = 'tab'

  ; ---------- 4. 判断第一行是否为表头：全部是合法数字则视为数据行 ----------
  toks0 = survey_split_fields(first, delim)
  nt0 = n_elements(toks0)
  is_header = 0B
  if nt0 gt 0 then begin
    allnum = 1B
    for j = 0L, nt0 - 1 do begin
      if survey_is_number(toks0[j]) eq 0 then allnum = 0B
    endfor
    is_header = (allnum eq 0)
  endif
  if is_header then first_data = 1L else first_data = 0L

  nrow = nclean - first_data
  if nrow le 0 then begin
    msg = 'No data rows were found after the header.'
    return
  endif

  ; ---------- 5. 统计最大列数，构造数据数组 data[列, 行] ----------
  ncols = nt0
  for i = first_data, nclean - 1 do begin
    t = survey_split_fields(clean[i], delim)
    n = n_elements(t)
    if n gt ncols then ncols = n
  endfor
  if ncols lt 2 then begin
    msg = 'At least two columns are required.'
    return
  endif

  data = strarr(ncols, nrow)
  for i = 0L, nrow - 1 do begin
    t = survey_split_fields(clean[first_data + i], delim)
    n = n_elements(t)
    if n gt ncols then n = ncols
    if n gt 0 then data[0:n-1, i] = t[0:n-1]
  endfor

  ; 字段名：有表头则取表头，缺失时用 COLn 补齐
  header = strarr(ncols)
  for j = 0L, ncols - 1 do begin
    nm = ''
    if is_header then begin
      if j lt nt0 then nm = toks0[j]
    endif
    if strtrim(nm, 2) eq '' then nm = 'COL' + strtrim(j + 1, 2)
    header[j] = strtrim(nm, 2)
  endfor

  ; ---------- 6. 组织返回说明 ----------
  if delim eq ',' then dn = 'comma' $
  else if delim eq ';' then dn = 'semicolon' $
  else if delim eq 'tab' then dn = 'tab' $
  else dn = 'whitespace'
  if is_header then hn = 'header detected' else hn = 'no header (generated field names)'
  msg = 'Loaded ' + strtrim(nrow, 2) + ' points, ' + strtrim(ncols, 2) + $
        ' columns; delimiter: ' + dn + ', ' + hn + '.'
  ok = 1
end
