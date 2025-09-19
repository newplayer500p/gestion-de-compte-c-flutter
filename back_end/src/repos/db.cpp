#include "db.hpp"
#include <iostream>
#include <sstream>
#include <mysqlx/xdevapi.h>

DB::DB(const Config &cfg) : cfg_(cfg) {
    try {
        // Tentative d'initialisation d'une session "globale" (optionnel)
        session_ = std::make_unique<mysqlx::Session>(
            cfg_.db_host, cfg_.db_port, cfg_.db_user, cfg_.db_pass
        );
        try {
            session_->sql("USE " + cfg_.db_name).execute();
        } catch (const mysqlx::Error &e) {
            std::cerr << "Warning: cannot 'USE' db in constructor: " << e.what() << std::endl;
            // Ne throw pas ici si la recherche de DB échoue : on conservera session_ valide ou on la reset
        }
        std::cout << "MySQL connexion (initiale) réussie!" << std::endl;
    } catch (const mysqlx::Error &err) {
        std::cerr << "DB connexion error (ctor): " << err.what() << std::endl;
        session_.reset();
        throw;
    } catch (const std::exception &ex) {
        std::cerr << "DB exception (ctor): " << ex.what() << std::endl;
        session_.reset();
        throw;
    }
}

mysqlx::Session& DB::session() {
    if (!session_) {
        throw std::runtime_error("Session MySQL non initialisée");
    }
    return *session_;
}

mysqlx::Schema DB::schema() {
    if (!session_) throw std::runtime_error("Session MySQL non initialisée (schema)");
    return session_->getSchema(cfg_.db_name);
}

std::unique_ptr<mysqlx::Session> DB::create_session() {
    try {
        auto s = std::make_unique<mysqlx::Session>(
            cfg_.db_host, cfg_.db_port, cfg_.db_user, cfg_.db_pass
        );
        s->sql("USE " + cfg_.db_name).execute();
        return s;
    } catch (const mysqlx::Error &err) {
        std::ostringstream oss;
        oss << "Failed to create DB session: " << err.what();
        throw std::runtime_error(oss.str());
    }
}
