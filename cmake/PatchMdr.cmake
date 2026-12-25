set(_mdr_src "${CMAKE_CURRENT_SOURCE_DIR}/third_party/SonyHeadphonesClient/libmdr/src")
set(_mdr_v1 "${_mdr_src}/HeadphonesV1.cpp")
set(_mdr_v1_patched "${CMAKE_CURRENT_BINARY_DIR}/mdr/HeadphonesV1.cpp")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${_mdr_v1}")

function(mdr_replace variable from to)
    string(FIND "${${variable}}" "${from}" position)
    if (position EQUAL -1)
        message(FATAL_ERROR "libmdr changed, review cmake/PatchMdr.cmake: ${from}")
    endif()
    string(REPLACE "${from}" "${to}" result "${${variable}}")
    set(${variable} "${result}" PARENT_SCOPE)
endfunction()

file(READ "${_mdr_v1}" _mdr_code)
mdr_replace(_mdr_code
    "SendCommandACK(t1::SetPowerOff)"
    "SendCommandACK(t1::SetPowerOff, {.settingValue = t1::PowerOffSettingValue::USER_POWER_OFF})")
mdr_replace(_mdr_code "t1::SetSystemExParamControlByWearingParam" "t1::SetSystemParamControlByWearingParam")
file(CONFIGURE OUTPUT "${_mdr_v1_patched}" CONTENT "${_mdr_code}" @ONLY)

get_target_property(_mdr_sources mdr SOURCES)
list(REMOVE_ITEM _mdr_sources "${_mdr_v1}")
set_property(TARGET mdr PROPERTY SOURCES ${_mdr_sources} "${_mdr_v1_patched}")
