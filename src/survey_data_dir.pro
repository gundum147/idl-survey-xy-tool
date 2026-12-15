;+
; NAME:
;   SURVEY_DATA_DIR
;
; PURPOSE:
;   返回本工程 data 子目录的完整路径，用作文件对话框的默认目录。
;   若无法确定工程位置，则返回当前工作目录。
;
; CALLING SEQUENCE:
;   result = SURVEY_DATA_DIR()
;-
function survey_data_dir
  compile_opt idl2

  dir = ''
  src = routine_filepath('survey_xy_tool')
  if src ne '' then begin
    root = file_dirname(file_dirname(src))     ; .../survey_xy_tool
    cand = root + '/data'
    if file_test(cand, /DIRECTORY) then dir = cand
  endif
  if dir eq '' then cd, current=dir
  return, dir
end
