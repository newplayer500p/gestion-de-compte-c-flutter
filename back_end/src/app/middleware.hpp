#pragma once
#include <crow.h>
#include <string>

struct SimpleCORS {
    struct context {};

    void before_handle(crow::request& req, crow::response &res, context&) {
        std::string origin = req.get_header_value("Origin");
        if (origin.empty()) origin = "*";

        res.add_header("Access-Control-Allow-Origin", origin);
        res.add_header("Access-Control-Allow-Methods", "GET,POST,PUT,DELETE,OPTIONS");
        std::string acrh = req.get_header_value("Access-Control-Request-Headers");
        if (!acrh.empty())
            res.add_header("Access-Control-Allow-Headers", acrh);
        else
            res.add_header("Access-Control-Allow-Headers", "Content-Type,Authorization,X-Requested-With");

        if (req.method == crow::HTTPMethod::Options) {
            res.code = 204;
            res.end(); // répond tout de suite au preflight
        }
    }

    void after_handle(crow::request& req, crow::response &res, context&) {
        // ré-appliquer les headers sur la réponse finale (au cas où le handler a retourné sa propre response)
        std::string origin = req.get_header_value("Origin");
        if (origin.empty()) origin = "*";
        res.add_header("Access-Control-Allow-Origin", origin);
        res.add_header("Access-Control-Expose-Headers", "Content-Type,Authorization");
    }
};
