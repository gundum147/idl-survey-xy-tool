;+
; NAME:
;   SURVEY_DETECT_XY
;
; PURPOSE:
;   自动识别 X、Y 坐标字段：
;   1) 先按字段名识别（如 X/Y、Easting/Northing、E/N、东坐标/北坐标 等）；
;   2) 字段名无法识别时，取前两个数值列作为 X、Y。
;   只有数值列才可能被识别为坐标列。
;
; CALLING SEQUENCE:
;   SURVEY_DETECT_XY, header, data, xcol, ycol, OK=ok, MSG=msg
;
; OUTPUT:
;   xcol, ycol : 识别出的列号（0 起）；失败时均为 -1
;   OK         : 1 成功，0 失败
;   MSG        : 识别依据说明
;-
pro survey_detect_xy, header, data, xcol, ycol, ok=ok, msg=msg
  compile_opt idl2

  ok = 0
  xcol = -1
  ycol = -1
  msg = ''

  dims = size(data, /DIMENSIONS)
  ncol = dims[0]
  if n_elements(header) ne ncol then begin
    msg = 'Header length does not match the number of columns.'
    return
  endif

  ; ---------- 1. 找出所有数值列 ----------
  numeric = bytarr(ncol)
  for j = 0L, ncol - 1 do begin
    if survey_column_numeric(data, j) then numeric[j] = 1B
  endfor
  if total(numeric) lt 2 then begin
    msg = 'fewer than two numeric columns were found.'
    return
  endif

  ; ---------- 2. 按字段名识别 ----------
  ; 比较前统一转为大写，去掉括号中的单位以及空格、下划线、连字符、点
  xnames = ['X', 'E', 'EAST', 'EASTING', 'XCOORD', 'XCOORDINATE', 'EASTCOORD', $
            'EASTINGCOORD', 'X坐标', '东坐标', '经度', 'LON', 'LONGITUDE']
  ynames = ['Y', 'N', 'NORTH', 'NORTHING', 'YCOORD', 'YCOORDINATE', 'NORTHCOORD', $
            'NORTHINGCOORD', 'Y坐标', '北坐标', '纬度', 'LAT', 'LATITUDE']

  fx = -1L
  fy = -1L
  for j = 0L, ncol - 1 do begin
    if numeric[j] then begin
      nm = strupcase(strtrim(header[j], 2))
      p = strpos(nm, '(')
      if p gt 0 then nm = strmid(nm, 0, p)
      nm = strjoin(strsplit(nm, '[ _.-]+', /REGEX, /EXTRACT))
      wx = where(xnames eq nm, cx)
      if (cx gt 0) && (fx lt 0) then fx = j
      wy = where(ynames eq nm, cy)
      if (cy gt 0) && (fy lt 0) then fy = j
    endif
  endfor

  if (fx ge 0) && (fy ge 0) && (fx ne fy) then begin
    xcol = fx
    ycol = fy
    ok = 1
    msg = 'Auto-detect (by field name): X = [' + strtrim(header[xcol], 2) + '], Y = [' + $
          strtrim(header[ycol], 2) + '].'
    return
  endif

  ; ---------- 3. 字段名无法识别：取前两个数值列 ----------
  idx = where(numeric, cnt)
  xcol = idx[0]
  ycol = idx[1]
  ok = 1
  msg = 'Auto-detect (field names not recognized, using first two numeric columns): X = [' + $
        strtrim(header[xcol], 2) + '], Y = [' + strtrim(header[ycol], 2) + '].'
end
