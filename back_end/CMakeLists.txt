cmake_minimum_required(VERSION 3.16)
project(mon_app_compte_backend LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(nlohmann_json CONFIG REQUIRED)
find_package(OpenSSL REQUIRED)
find_package(unofficial-mysql-connector-cpp CONFIG REQUIRED)

add_definitions(-D_WIN32_WINNT=0x0601) # cible Windows 7 ou supérieure

add_executable(server
    src/main.cpp
    src/app/run_server.cpp
    src/app/routes.cpp
    src/services/auth_service.cpp
    src/services/account_service.cpp
    src/services/transaction_service.cpp
    src/services/log_service.cpp
    src/repos/db.cpp
)

target_include_directories(server PRIVATE
    ${CMAKE_SOURCE_DIR}/src
    D:/INSTALLER/vcpkg/installed/x64-windows/include  # pour jwt-cpp
)
target_link_libraries(server PRIVATE
    nlohmann_json::nlohmann_json
    OpenSSL::SSL
    OpenSSL::Crypto
    unofficial::mysql-connector-cpp::connector
    "D:/INSTALLER/vcpkg/installed/x64-windows/lib/argon2.lib"
)
