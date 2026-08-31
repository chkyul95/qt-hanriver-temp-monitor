cmake_minimum_required(VERSION 3.16)
project(HanRiverTemp)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

# Qt 6 컴포넌트 로드
find_package(Qt6 REQUIRED COMPONENTS Gui Qml Quick Network)

# 실행 파일 선언 (진입점 main.cpp만 선언)
qt_add_executable(HanRiverTemp WIN32
    main.cpp
)

# Qt 6 스타일의 QML 모듈 정의 (C++ 소스를 SOURCES로 명시하여 QML_ELEMENT 스캔 활성화)
qt_add_qml_module(HanRiverTemp
    URI HanRiverTemp
    VERSION 1.0
    QML_FILES Main.qml
    SOURCES
        HanRiverController.h
        HanRiverController.cpp
)

target_link_libraries(HanRiverTemp PRIVATE
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::Network
)