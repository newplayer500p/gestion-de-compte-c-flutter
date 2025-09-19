#pragma once
#include <crow.h>
#include "../repos/db.hpp"
#include "../services/auth_service.hpp"
#include "../utils/config.hpp"

// template pour pouvoir accepter n'importe quel middleware
template<typename Middleware>
void register_routes(crow::App<Middleware> &app, DB &db, const Config &cfg);