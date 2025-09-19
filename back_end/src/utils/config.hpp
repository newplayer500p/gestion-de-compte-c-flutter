#pragma once
#include <string>

struct Config {
    std::string db_host = "127.0.0.1";
    std::string db_user = "root";
    std::string db_pass = "newplayer500p";   // change pour ton mot de passe MySQL
    std::string db_name = "mon_app_compte";
    unsigned int db_port = 33060;

    unsigned int server_port = 3000;
    std::string jwt_secret = "mon_token_secret"; // change pour un secret plus sûr

    static Config load() {
        return Config{};
    }
};
