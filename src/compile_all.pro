;+
; NAME:
;   COMPILE_ALL
;
; PURPOSE:
;   一次性编译本工程 src 目录下的全部 IDL 程序文件。
;   在 IDL 命令行中先切换到 src 目录，再执行：
;       .COMPILE compile_all
;       COMPILE_ALL
;   之后即可运行主程序 SURVEY_XY_TOOL。
;-
pro compile_all
  compile_opt idl2

  ; 本程序文件所在目录（即 src 目录）
  dir = file_dirname(routine_filepath('compile_all'))
  sep = path_sep(/SEARCH_PATH)

  ; 临时把 src 目录加入搜索路径，使 RESOLVE_ROUTINE 能找到各文件
  oldpath = !PATH
  !PATH = dir + sep + !PATH

  files = file_search(dir + sep + '*.pro', count=n)
  if n gt 0 then begin
    names = strarr(n)
    for i = 0L, n - 1 do names[i] = file_basename(files[i], '.pro')
    resolve_routine, names, /EITHER, /COMPILE_FULL_FILE
  endif

  !PATH = oldpath
  print, 'Compiled ' + strtrim(n, 2) + ' IDL source file(s).'
end
