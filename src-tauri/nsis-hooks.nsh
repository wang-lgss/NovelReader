!macro NSIS_HOOK_POSTUNINSTALL
  ; Tauri 的“删除应用数据”复选框只清理 APPDATA/LOCALAPPDATA，
  ; 本程序的数据默认放在安装目录，因此在这里同步清理。
  StrCmp $DeleteAppDataCheckboxState "1" 0 nsis_skip_delete_data

  Delete "$INSTDIR\books.json"
  Delete "$INSTDIR\online-books.json"
  Delete "$INSTDIR\settings.json"
  Delete "$INSTDIR\fanqie-device.json"
  Delete "$INSTDIR\store-progress.json"
  Delete "$INSTDIR\books.pre-online-v1.json"
  Delete "$INSTDIR\store-progress.pre-online-v1.json"

  RMDir /r "$INSTDIR\data"
  RMDir /r "$INSTDIR\books"
  RMDir /r "$INSTDIR\webview2"
  RMDir /r "$INSTDIR\logs"
  RMDir "$INSTDIR"

  nsis_skip_delete_data:
!macroend
