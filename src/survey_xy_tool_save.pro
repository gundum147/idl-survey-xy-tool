;+
; “Save TXT...” / “Save CSV...” 按钮：弹出保存对话框，把当前工作数据写入新文件
;   kind : 'txt'（制表符分隔的文本）或 'csv'（逗号分隔）
;-
pro survey_xy_tool_save, stash, kind
  compile_opt idl2

  if stash.has_data eq 0 then begin
    survey_xy_log, stash, 'No data loaded - nothing to save.'
    return
  endif

  work = *(stash.p_work)
  head = *(stash.p_head)

  if kind eq 'csv' then begin
    ext = 'csv'
    delim = ','
    title = 'Save processed points as CSV'
  endif else begin
    ext = 'txt'
    delim = 'tab'
    title = 'Save processed points as TXT'
  endelse

  ; 默认保存到输入文件所在目录，文件名为 <原文件名>_result.<ext>
  defdir = survey_data_dir()
  base = 'survey_points'
  if stash.fname ne '' then begin
    d = file_dirname(stash.fname)
    if file_test(d, /DIRECTORY) then defdir = d
    base = file_basename(stash.fname)
    p = strpos(base, '.', /REVERSE_SEARCH)
    if p gt 0 then base = strmid(base, 0, p)
  endif
  defname = base + '_result.' + ext

  file = dialog_pickfile(/WRITE, TITLE=title, FILE=defname, PATH=defdir, $
                         FILTER='*.' + ext, DEFAULT_EXTENSION=ext, $
                         OVERWRITE_PROMPT=1, DIALOG_PARENT=stash.top)
  if file eq '' then return

  ; 若用户输入的名字没有扩展名，补上扩展名
  bname = file_basename(file)
  if strpos(bname, '.') lt 0 then file = file + '.' + ext

  ; 写入文件
  survey_write_points, file, head, work, delim, ok=ok, msg=msg
  if ok then begin
    survey_xy_log, stash, survey_ascii_text(msg)
  endif else begin
    survey_xy_log, stash, 'Save failed: ' + survey_ascii_text(msg)
  endelse
end
