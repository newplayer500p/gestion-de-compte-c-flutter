#pragma once

#include <memory>
#include <string>
#include <mysqlx/xdevapi.h>
#include "../utils/config.hpp" // Assure-toi que Config est défini dans ce fichier

class DB {
public:
    explicit DB(const Config &cfg);
    mysqlx::Session& session(); // garde pour compatibilité, mais évite l'utiliser pour concurrence
    mysqlx::Schema schema();
    std::unique_ptr<mysqlx::Session> create_session();

    // disable copy
    DB(const DB&) = delete;
    DB& operator=(const DB&) = delete;

private:
    Config cfg_;
    std::unique_ptr<mysqlx::Session> session_;
};
