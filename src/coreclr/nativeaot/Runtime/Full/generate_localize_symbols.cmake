# Licensed to the .NET Foundation under one or more agreements.
# The .NET Foundation licenses this file to you under the MIT license.

# Portable helper invoked via `cmake -P` to generate the sorted, unique symbol
# localization list for NativeAOT's bundled libunwind without relying on POSIX
# `sh` or GNU `sort` (which breaks on Windows-hosted cross builds).

if(NOT DEFINED NM_TOOL OR NM_TOOL STREQUAL "")
    message(FATAL_ERROR "NM_TOOL must be specified.")
endif()
if(NOT DEFINED OUTPUT_FILE OR OUTPUT_FILE STREQUAL "")
    message(FATAL_ERROR "OUTPUT_FILE must be specified.")
endif()
if(NOT DEFINED OBJECT_FILES OR OBJECT_FILES STREQUAL "")
    message(FATAL_ERROR "OBJECT_FILES must be specified.")
endif()

string(REPLACE "|" ";" _object_files "${OBJECT_FILES}")

execute_process(
    COMMAND "${NM_TOOL}" --extern-only --defined-only --format=just-symbols ${_object_files}
    OUTPUT_VARIABLE _nm_output
    ERROR_VARIABLE _nm_error
    RESULT_VARIABLE _nm_result
)
if(NOT _nm_result EQUAL 0)
    message(FATAL_ERROR "Failed to extract libunwind symbols with '${NM_TOOL}' (exit code ${_nm_result}): ${_nm_error}")
endif()

string(REPLACE "\r\n" "\n" _nm_output "${_nm_output}")
string(REPLACE "\n" ";" _symbols "${_nm_output}")
list(REMOVE_ITEM _symbols "")
list(SORT _symbols)
list(REMOVE_DUPLICATES _symbols)
list(JOIN _symbols "\n" _sorted_output)
if(NOT _sorted_output STREQUAL "")
    string(APPEND _sorted_output "\n")
endif()

file(WRITE "${OUTPUT_FILE}" "${_sorted_output}")
