cmake_minimum_required(VERSION 3.16)

project(RTPlayer VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 Svg)

qt_standard_project_setup(REQUIRES 6.10)

# Content of downloaded design from Figma to Qt or similar
if(EXISTS "${CMAKE_CURRENT_LIST_DIR}/importedcontent/CMakeLists.txt")
    add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/importedcontent)
endif()

qt_add_executable(appRTPlayer
    main.cpp
)

qt_add_qml_module(appRTPlayer
    URI RTPlayer
    QML_FILES
        qml/Main.qml
        qml/page/Home.qml
        qml/page/Player.qml
        qml/components/Icon.qml
        qml/components/SearchBox.qml
        qml/components/TitleBar.qml
        qml/components/NavItem.qml
        qml/components/TagBar.qml
        qml/components/VideoCard.qml
    SOURCES
        core/ThemeManager.h
        core/ThemeManager.cpp
    RESOURCES
        assets/images/logo.png
        assets/icons/chevron-left.svg
        assets/icons/chevron-right.svg
        assets/icons/clock.svg
        assets/icons/heart.svg
        assets/icons/house.svg
        assets/icons/layout-grid.svg
        assets/icons/maximize.svg
        assets/icons/minus.svg
        assets/icons/moon.svg
        assets/icons/pause.svg
        assets/icons/picture-in-picture-2.svg
        assets/icons/pin.svg
        assets/icons/play.svg
        assets/icons/plus.svg
        assets/icons/rectangle-horizontal-play.svg
        assets/icons/search.svg
        assets/icons/settings.svg
        assets/icons/share-2.svg
        assets/icons/square-text.svg
        assets/icons/square.svg
        assets/icons/sun.svg
        assets/icons/thumbs-up.svg
        assets/icons/user.svg
        assets/icons/volume-2.svg
        assets/icons/x.svg
)

target_include_directories(appRTPlayer
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}
        ${CMAKE_CURRENT_SOURCE_DIR}/core
)

target_compile_definitions(appRTPlayer
    PRIVATE QT_MESSAGELOGCONTEXT
)

set_target_properties(appRTPlayer PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE $<CONFIG:Release>
)

target_link_libraries(appRTPlayer
    PRIVATE
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::Svg
)

install(TARGETS appRTPlayer
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
