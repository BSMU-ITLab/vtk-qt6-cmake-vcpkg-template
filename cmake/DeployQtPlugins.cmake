# Deploy Qt plugins next to the exe; vcpkg applocal covers DLLs but not plugins.
# windeployqt is unusable here: --debug breaks on vcpkg's split tree.
# ONLY_IF_DIFFERENT keeps incremental builds cheap.
if(CONFIG STREQUAL "Debug")
  set(sub "debug/")
  set(s "d")
else()
  set(sub "")
  set(s "")
endif()

set(types platforms styles imageformats iconengines generic networkinformation tls)
foreach(type IN LISTS types)
  file(MAKE_DIRECTORY "${DEST}/${type}")
  file(GLOB files "${QT_TREE}/${sub}Qt6/plugins/${type}/*")
  foreach(f IN LISTS files)
    get_filename_component(name "${f}" NAME)
    file(COPY_FILE "${f}" "${DEST}/${type}/${name}" ONLY_IF_DIFFERENT)
  endforeach()
endforeach()

# Plugin dependencies outside the exe's link closure, so applocal misses them.
foreach(lib Qt6Svg Qt6Network)
  file(COPY_FILE "${QT_TREE}/${sub}bin/${lib}${s}.dll" "${DEST}/${lib}${s}.dll" ONLY_IF_DIFFERENT)
endforeach()
# libjpeg-turbo keeps the same file name in debug builds.
file(COPY_FILE "${QT_TREE}/${sub}bin/jpeg62.dll" "${DEST}/jpeg62.dll" ONLY_IF_DIFFERENT)
