# DLL deps of plugins/QML loaded from the tree: the Windows loader resolves them
# next to the exe, and applocal misses them because the exe does not link them.
# ONLY_IF_DIFFERENT keeps incremental builds cheap.
if(CONFIG STREQUAL "Debug")
  set(sub "debug/")
  set(s "d")
else()
  set(sub "")
  set(s "")
endif()

foreach(lib Qt6Svg Qt6Network)
  file(COPY_FILE "${QT_TREE}/${sub}bin/${lib}${s}.dll" "${DEST}/${lib}${s}.dll" ONLY_IF_DIFFERENT)
endforeach()
# libjpeg-turbo keeps the same file name in debug builds.
file(COPY_FILE "${QT_TREE}/${sub}bin/jpeg62.dll" "${DEST}/jpeg62.dll" ONLY_IF_DIFFERENT)
