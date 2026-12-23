cmake_minimum_required(VERSION 3.24)

project(
    ResurrectInPlace
    VERSION 1.7.0
    LANGUAGES CXX
)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(CommonLibSSE CONFIG REQUIRED)

add_library(ResurrectInPlace SHARED
    src/Plugin.cpp
    src/PluginMetadata.cpp
    src/Papyrus.cpp
    src/Runtime.cpp
    src/DamageHook.cpp
    src/MoreRagdollBridge.cpp
    src/Serialization.cpp
    include/RIP/PCH.h
    include/RIP/Runtime.h
    include/RIP/DamagePolicy.h
    include/RIP/MoreRagdollAPI.h
    include/RIP/MoreRagdollBridge.h
    include/RIP/DamageHook.h
    include/RIP/Papyrus.h
    include/RIP/Serialization.h
)

target_link_libraries(ResurrectInPlace PRIVATE CommonLibSSE::CommonLibSSE)
target_include_directories(ResurrectInPlace PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include)
target_precompile_headers(ResurrectInPlace PRIVATE include/RIP/PCH.h)

target_compile_definitions(
    ResurrectInPlace
    PRIVATE
        RIP_VERSION_MAJOR=${PROJECT_VERSION_MAJOR}
        RIP_VERSION_MINOR=${PROJECT_VERSION_MINOR}
        RIP_VERSION_PATCH=${PROJECT_VERSION_PATCH}
)

if(MSVC)
    target_compile_options(
        ResurrectInPlace
        PRIVATE
            /W4
            /WX
            /permissive-
            /Zc:preprocessor
            /utf-8
            /EHsc
    )
endif()

set_property(TARGET ResurrectInPlace PROPERTY INTERPROCEDURAL_OPTIMIZATION_RELEASE TRUE)

install(TARGETS ResurrectInPlace RUNTIME DESTINATION "SKSE/Plugins")
