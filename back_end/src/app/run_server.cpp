#include "run_server.hpp"
#include "middleware.hpp"   // Pour SimpleCORS
#include "routes.hpp"
#include "../repos/db.hpp"
#include "../utils/config.hpp"
#include <iostream>

void run_server(const Config &cfg) {
    // App avec un seul middleware SimpleCORS
    crow::App<SimpleCORS> app;

    DB db(cfg);

    // Configurer le middleware CORS
    SimpleCORS cors;
    app.get_middleware<SimpleCORS>() = cors;

    // Test immédiat de la session (optionnel)
    try {
        auto& sess = db.session();
        std::cout << "DB session test: SUCCESS" << std::endl;
    }
    catch (const std::exception &e) {
        std::cerr << "DB test failed: " << e.what() << std::endl;
        return;
    }

    register_routes(app, db, cfg);

    app.port(cfg.server_port).concurrency(1).run();
}
